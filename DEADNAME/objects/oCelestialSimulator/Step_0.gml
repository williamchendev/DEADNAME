/// @description Camera & Depth Sorting Event
// Calculates the Camera Matricies used for 3D Object View and Projection while performing the Celestial Simulator's Object Depth Sorting Behaviour for the Rendering Pipeline in the active Solar System being viewed

if (keyboard_check_released(ord("U")))
{
	room_goto(rAdobeHouse_House);
	call_later(2, time_source_units_frames, CelestialSimulator.deactivate_celestial_sim, false);
}

if (keyboard_check_released(ord("Y")))
{
	CelestialSimulator.activate_celestial_sim();
	room_goto(_Celestial);
	global_clock_delta_time_multiplier = 1;
}

// Check if Celestial Simulator is Active
if (!active)
{
	// Inactive - Early Return
	return;
}

// Clear Celestial Simulator Solar System Depth Sorting Arrays
array_resize(solar_system_render_depth_sorting_index_array, 0);
array_resize(solar_system_render_depth_sorting_depth_array, 0);

// Check if Solar System exists and is being viewed
if (solar_system_index == -1)
{
	// Not currently viewing a Solar System - Early Return
	return;
}

#region Camera Behaviour 
// Establish Solar System from Solar Systems Array
var temp_solar_system = solar_systems[solar_system_index];

// Solar System's Camera Observation Behaviour - Establish Camera Position, Rotation, & View Matrix
if (instance_exists(camera_observing_instance))
{
	// Perform Camera Observing Instance's Zoom In & Zoom Out Behaviour
	if (mouse_wheel_up())
	{
		// Zoom In Effect
		camera_observing_instance_radius_offset_value -= camera_observing_instance_zoom_spd * frame_delta;
		camera_observing_instance_radius_offset_value = clamp(camera_observing_instance_radius_offset_value, 0, 1);
	}
	else if (mouse_wheel_down())
	{
		// Zoom Out Effect
		camera_observing_instance_radius_offset_value += camera_observing_instance_zoom_spd * frame_delta;
		camera_observing_instance_radius_offset_value = clamp(camera_observing_instance_radius_offset_value, 0, 1);
	}
	
	// Perform Camera Observing Instance's Click Drag Behaviour
	if (camera_observing_drag)
	{
		var temp_camera_observing_instance_drag_spd = lerp(camera_observing_instance_drag_spd_min, camera_observing_instance_drag_spd_max, camera_observing_instance_radius_offset_value);
		camera_observing_polar_horizontal_angle = camera_observing_drag_polar_horizontal_angle + (camera_observing_drag_start_x - GameManager.cursor_x) * temp_camera_observing_instance_drag_spd;
		camera_observing_polar_vertical_angle = camera_observing_drag_polar_vertical_angle + (GameManager.cursor_y - camera_observing_drag_start_y) * temp_camera_observing_instance_drag_spd;
	}
	
	// Establish Camera Observing Instance Default Observation Behaviour Variables
	var temp_camera_observing_instance_radius = 0;
	
	var temp_camera_observing_instance_radius_min = 150;
	var temp_camera_observing_instance_radius_max = 600;
	
	// Find Camera Celestial Object Observing Instance's Observation Behaviour Variables
	switch (camera_observing_instance.celestial_object_type)
	{
		case CelestialObjectType.Sun:
			temp_camera_observing_instance_radius = camera_observing_instance.radius;
		case CelestialObjectType.Planet:
			temp_camera_observing_instance_radius = camera_observing_instance.radius + camera_observing_instance.elevation;
			break;
		default:
			break;
	}
	
	// Calculate Camera Observing Radius Offset from Offset Value for Zoom In/Out Effect
	var temp_camera_observing_vector_length_offset = lerp(temp_camera_observing_instance_radius_min, temp_camera_observing_instance_radius_max, camera_observing_instance_radius_offset_value);
	
	// Apply Horizontal Wrap and Vertical Clamp to Camera Observing Polar Direction Angles
	camera_observing_polar_horizontal_angle = ((camera_observing_polar_horizontal_angle mod 360) + 360) mod 360;
	camera_observing_polar_vertical_angle = clamp(camera_observing_polar_vertical_angle, -89.5, 89.5);
	
	// Calculate Camera Observation Vector from Camera Observing Polar Direction Angles
	var temp_observing_vector_x = dcos(camera_observing_polar_vertical_angle) * dcos(camera_observing_polar_horizontal_angle);
	var temp_observing_vector_y = dsin(camera_observing_polar_vertical_angle);
	var temp_observing_vector_z = dcos(camera_observing_polar_vertical_angle) * dsin(camera_observing_polar_horizontal_angle);
	
	// Calculate Camera Observing Instance's Rotation Matrices
	var temp_observing_rotation_matrix = rotation_matrix_from_euler_angles(camera_observing_instance.euler_angle_x, camera_observing_instance.euler_angle_y, camera_observing_instance.euler_angle_z);
	
	// Rotate Camera Observation Vector by the Camera Observing Instance's Rotation Matrices
	var temp_observing_rotated_vector_x = temp_observing_vector_x * temp_observing_rotation_matrix[0] + temp_observing_vector_y * temp_observing_rotation_matrix[4] + temp_observing_vector_z * temp_observing_rotation_matrix[8];
	var temp_observing_rotated_vector_y = temp_observing_vector_x * temp_observing_rotation_matrix[1] + temp_observing_vector_y * temp_observing_rotation_matrix[5] + temp_observing_vector_z * temp_observing_rotation_matrix[9];
	var temp_observing_rotated_vector_z = temp_observing_vector_x * temp_observing_rotation_matrix[2] + temp_observing_vector_y * temp_observing_rotation_matrix[6] + temp_observing_vector_z * temp_observing_rotation_matrix[10];
	
	// Set Camera Position relative to Camera's Observing Instance
	camera_position_x = camera_observing_instance.x + temp_observing_rotated_vector_x * (temp_camera_observing_instance_radius + temp_camera_observing_vector_length_offset);
	camera_position_y = camera_observing_instance.y + temp_observing_rotated_vector_y * (temp_camera_observing_instance_radius + temp_camera_observing_vector_length_offset);
	camera_position_z = camera_observing_instance.z + temp_observing_rotated_vector_z * (temp_camera_observing_instance_radius + temp_camera_observing_vector_length_offset);
	
	// Build Camera Rotation Matrix from Observation Direction and Up Direction relative to the Camera Observing Instance as that the Camera is vertically aligned with the Camera Observing Instance's Poles and will horizontally wrap around the Camera Observing Instance
	matrix_build_lookat(camera_position_x, camera_position_y, camera_position_z, camera_observing_instance.x, camera_observing_instance.y, camera_observing_instance.z, temp_observing_rotation_matrix[4], temp_observing_rotation_matrix[5], temp_observing_rotation_matrix[6], camera_view_matrix);
	
	// Delete Unused Array
	array_resize(temp_observing_rotation_matrix, 0);
}
else
{
	// Reset Camera Observation Settings
	camera_observing_instance = noone;
	
	camera_observing_polar_horizontal_angle = 0;
	camera_observing_polar_vertical_angle = 0;
	
	// DEBUG KEYBOARD CONTROLS
	var temp_camera_move_spd = 2;
	
	if (keyboard_check(ord("A")))
	{
		camera_position_x -= temp_camera_move_spd * frame_delta;
	}
	else if (keyboard_check(ord("D")))
	{
		camera_position_x += temp_camera_move_spd * frame_delta;
	}
	
	if (keyboard_check(ord("W")))
	{
		camera_position_z += temp_camera_move_spd * frame_delta;
	}
	else if (keyboard_check(ord("S")))
	{
		camera_position_z -= temp_camera_move_spd * frame_delta;
	}
	
	if (keyboard_check(vk_space))
	{
		camera_position_y += temp_camera_move_spd * frame_delta;
	}
	else if (keyboard_check(vk_lcontrol))
	{
		camera_position_y -= temp_camera_move_spd * frame_delta;
	}
	
	//
	look_dir -= (window_mouse_get_x() - window_get_width() / 2) / 10;
    look_pitch -= (window_mouse_get_y() - window_get_height() / 2) / 10;
    look_pitch = clamp(look_pitch, 10, 80);

    window_mouse_set(window_get_width() / 2, window_get_height() / 2);
	
	var camera_distance = 160;
	var xto = camera_position_x;
	var yto = camera_position_y;
	var zto = camera_position_z;
	var xfrom = xto - camera_distance * dsin(look_dir);
	var yfrom = yto + camera_distance * dsin(look_pitch);
	var zfrom = zto + camera_distance * dcos(look_dir);
	
	matrix_build_lookat(xfrom, yfrom, zfrom, xto, yto, zto, 0, 1, 0, camera_view_matrix);
	
	if (keyboard_check(vk_escape))
	{
		game_end();
	}
}
#endregion

// Establish Perspective Camera Projection Matrix
matrix_build_projection_perspective_fov(-camera_fov, -GameManager.game_width / GameManager.game_height, camera_z_near, camera_z_far, camera_projection_matrix);

// Establish Camera Aspect & Perspective FOV Variables for Frustum Culling Behaviour
var temp_camera_aspect = GameManager.game_width / GameManager.game_height;

var temp_camera_fov_radians = (camera_fov * pi) / 180;
var temp_camera_half_v = tan(temp_camera_fov_radians / 2);
var temp_camera_half_h = temp_camera_half_v * temp_camera_aspect;

// Establish Camera Vectors from Camera's Rotation Matrix
var temp_camera_right_vector_magnitude = sqrt(dot_product_3d(camera_view_matrix[0], camera_view_matrix[4], camera_view_matrix[8], camera_view_matrix[0], camera_view_matrix[4], camera_view_matrix[8]));
var temp_camera_right_vector_normalized = [ camera_view_matrix[0] / temp_camera_right_vector_magnitude, camera_view_matrix[4] / temp_camera_right_vector_magnitude, camera_view_matrix[8] / temp_camera_right_vector_magnitude ];

var temp_camera_up_vector_magnitude = sqrt(dot_product_3d(camera_view_matrix[1], camera_view_matrix[5], camera_view_matrix[9], camera_view_matrix[1], camera_view_matrix[5], camera_view_matrix[9]));
var temp_camera_up_vector_normalized = [ camera_view_matrix[1] / temp_camera_up_vector_magnitude, camera_view_matrix[5] / temp_camera_up_vector_magnitude, camera_view_matrix[9] / temp_camera_up_vector_magnitude ];

var temp_camera_forward_vector_magnitude = sqrt(dot_product_3d(camera_view_matrix[2], camera_view_matrix[6], camera_view_matrix[10], camera_view_matrix[2], camera_view_matrix[6], camera_view_matrix[10]));
var temp_camera_forward_vector_normalized = [ camera_view_matrix[2] / temp_camera_forward_vector_magnitude, camera_view_matrix[6] / temp_camera_forward_vector_magnitude, camera_view_matrix[10] / temp_camera_forward_vector_magnitude ];

// Create Camera Render Near and Far Positions
var temp_render_start_x = camera_position_x + temp_camera_forward_vector_normalized[0] * (camera_z_near + camera_z_near_depth_overpass);
var temp_render_start_y = camera_position_y + temp_camera_forward_vector_normalized[1] * (camera_z_near + camera_z_near_depth_overpass);
var temp_render_start_z = camera_position_z + temp_camera_forward_vector_normalized[2] * (camera_z_near + camera_z_near_depth_overpass);

var temp_render_end_x = camera_position_x + temp_camera_forward_vector_normalized[0] * camera_z_far;
var temp_render_end_y = camera_position_y + temp_camera_forward_vector_normalized[1] * camera_z_far;
var temp_render_end_z = camera_position_z + temp_camera_forward_vector_normalized[2] * camera_z_far;

// Calculate Camera's Depth Render Vector
var temp_dx = temp_render_end_x - temp_render_start_x;
var temp_dy = temp_render_end_y - temp_render_start_y;
var temp_dz = temp_render_end_z - temp_render_start_z;

var temp_dm = dot_product_3d(temp_dx, temp_dy, temp_dz, temp_dx, temp_dy, temp_dz);

// Iterate through Solar System's Celestial Objects to Calculate their Depths from the Camera's Render Orientation
var temp_celestial_object_index = 0;
var temp_celestial_object_count = array_length(temp_solar_system);

repeat (temp_celestial_object_count)
{
	// Find Celestial Object Instance within Solar System at Index
	var temp_celestial_object_instance = temp_solar_system[temp_celestial_object_index];
	
	// Calculate Vector from Camera to Celestial Object
	var temp_vx = temp_celestial_object_instance.x - temp_render_start_x;
	var temp_vy = temp_celestial_object_instance.y - temp_render_start_y;
	var temp_vz = temp_celestial_object_instance.z - temp_render_start_z;
	
	// Compute the Projection Scalar (dot(v, d) / dot(d, d))
	var temp_projection_scalar = dot_product_3d(temp_vx, temp_vy, temp_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
	
	// Calculate Celestial Object Depth from Camera's Position, Rotation, and Forward Vector
	var temp_celestial_object_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_projection_scalar);
	
	// Index Celestial Object's Depth into Celestial Simulator's Render Depth Sorting Arrays
	array_push(solar_system_render_depth_sorting_depth_array, temp_celestial_object_depth);
	
	// Celestial Object Frustum Culling Behaviour
	if (temp_celestial_object_instance.frustum_culling)
	{
		// Establish Celestial Object Frustum Culling Radius
		var temp_frustum_culling_radius = temp_celestial_object_instance.frustum_culling_radius;
		
		// Celestial Object Frustum Depth Culling
		if (temp_celestial_object_depth + temp_frustum_culling_radius < camera_z_near)
		{
			// Increment Celestial Object Index
			temp_celestial_object_index++;
			
			// Celestial Object Frustum Depth Culled - Skip Celestial Object
			continue;
		}
		
		// Calculate Celestial Object Frustum Culling Vectors
		var temp_camera_to_object_vector_x = temp_celestial_object_instance.x - camera_position_x;
		var temp_camera_to_object_vector_y = temp_celestial_object_instance.y - camera_position_y;
		var temp_camera_to_object_vector_z = temp_celestial_object_instance.z - camera_position_z;
		
		// Calculate Celestial Object Frustum Culling Dot Products
		var temp_camera_right_to_object_dot_product = dot_product_3d(temp_camera_to_object_vector_x, temp_camera_to_object_vector_y, temp_camera_to_object_vector_z, temp_camera_right_vector_normalized[0], temp_camera_right_vector_normalized[1], temp_camera_right_vector_normalized[2]);
		var temp_camera_up_to_object_dot_product = dot_product_3d(temp_camera_to_object_vector_x, temp_camera_to_object_vector_y, temp_camera_to_object_vector_z, temp_camera_up_vector_normalized[0], temp_camera_up_vector_normalized[1], temp_camera_up_vector_normalized[2]);
		var temp_camera_forward_to_object_dot_product = dot_product_3d(temp_camera_to_object_vector_x, temp_camera_to_object_vector_y, temp_camera_to_object_vector_z, temp_camera_forward_vector_normalized[0], temp_camera_forward_vector_normalized[1], temp_camera_forward_vector_normalized[2]);
		
		// Check if Celestial Object can be Horizontally Frustum Culled
		var temp_camera_frustum_half_width = temp_camera_half_h * temp_camera_forward_to_object_dot_product * 2;
		
		if (temp_camera_right_to_object_dot_product < -temp_camera_frustum_half_width - temp_frustum_culling_radius or temp_camera_right_to_object_dot_product > temp_camera_frustum_half_width + temp_frustum_culling_radius) 
		{
			// Increment Celestial Object Index
			temp_celestial_object_index++;
			
			// Celestial Object Frustum Culled - Skip Celestial Object
			continue;
		}
		
		// Check if Celestial Object can be Vertically Frustum Culled
		var temp_camera_frustum_half_height = temp_camera_half_v * temp_camera_forward_to_object_dot_product * 2;
		
		if (temp_camera_up_to_object_dot_product < -temp_camera_frustum_half_height - temp_frustum_culling_radius or temp_camera_up_to_object_dot_product > temp_camera_frustum_half_height + temp_frustum_culling_radius) 
		{
			// Increment Celestial Object Index
			temp_celestial_object_index++;
			
			// Celestial Object Frustum Culled - Skip Celestial Object
			continue;
		}
	}
	
	// Establish Celestial Object's Rotation Matrix 
	var temp_celestial_obj_rotation_matrix = temp_celestial_object_instance.rotation_matrix;
	
	// Reset Celestial Object's Sub Object Layers Toggle
	temp_celestial_object_instance.sub_objects_render_enabled = false;
	
	// Check if Celestial Object is eligible to Render its Sub Object Layers
	if (temp_celestial_object_instance == camera_observing_instance)
	{
		// Celestial Object is being Inspected - Render Sub Object Layers
		temp_celestial_object_instance.sub_objects_render_enabled = true;
		
		// Celestial Object Inspection UI Precalculation Behaviour
		if (instance_exists(sub_object_selected_instance))
		{
			// Perform Selected Sub Object's UI Precalculation Behaviour based on Selected Sub Object's Type
			switch (sub_object_selected_instance.celestial_sub_object_type)
			{
				case CelestialSubObjectType.Unit:
					// Unit Pathfinding UI Precalculation Behaviour
					if (!temp_celestial_object_instance.pathfinding_enabled or is_undefined(sub_object_selected_instance.pathfinding_path))
					{
						// Pathfinding is not enabled on the Selected Unit's Celestial Object or does not have a Pathfinding Path to render UI for - Skip Pathfinding UI Behaviour
						break;
					}
					
					// Clear Selected Unit Movement Path UI Arrays
					if (selected_unit_movement_path_entries > 0)
					{
						array_resize(selected_unit_movement_path_depth_sorting_index_array, 0);
						array_resize(selected_unit_movement_path_depth_sorting_depth_array, 0);
						array_resize(selected_unit_movement_path_point_a_position_x_array, 0);
						array_resize(selected_unit_movement_path_point_a_position_y_array, 0);
						array_resize(selected_unit_movement_path_point_a_alpha_array, 0);
						array_resize(selected_unit_movement_path_point_b_position_x_array, 0);
						array_resize(selected_unit_movement_path_point_b_position_y_array, 0);
						array_resize(selected_unit_movement_path_point_b_alpha_array, 0);
					}
					
					// Reset Selected Unit Movement Path UI Entries Count
					selected_unit_movement_path_entries = 0;
					
					// Check if Unit Behaviour allows for Pathfinding UI to be rendered
					if (sub_object_selected_instance.engaged_in_battle and sub_object_selected_instance.unit_behaviour != CelestialUnitBehaviourType.Retreat)
					{
						// Units engaged in Combat should not show their Pathfinding UI as it creates too much visual clutter - Early Break
						break;
					}
					
					if (sub_object_selected_instance.unit_behaviour == CelestialUnitBehaviourType.Avoid)
					{
						// Units performing their Avoid Behaviour should not show their Pathfinding UI as the paths created by the Avoid Behaviour look short, terrible, and unnatural - Early Break
						break;
					}
					
					// Iterate through Selected Sub Object Unit's Pathfinding Path Array to create Path UI
					var temp_selected_unit_pathfinding_path_index = 0;
					
					repeat (sub_object_selected_instance.pathfinding_path.path_size)
					{
						// Check if Selected Unit has progressed past the given Pathfinding Path Index
						if (sub_object_selected_instance.pathfinding_path_index > temp_selected_unit_pathfinding_path_index)
						{
							// Increment Selected Unit's Pathfinding Path Index
							temp_selected_unit_pathfinding_path_index++;
							continue;
						}
						
						// Find Selected Unit's Pathfinding Path Node Positions & Elevations
						var temp_ui_path_a_local_x, temp_ui_path_a_local_y, temp_ui_path_a_local_z, temp_ui_path_a_local_elevation;
						
						var temp_ui_path_b_local_x = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_x, temp_selected_unit_pathfinding_path_index);
						var temp_ui_path_b_local_y = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_y, temp_selected_unit_pathfinding_path_index);
						var temp_ui_path_b_local_z = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_z, temp_selected_unit_pathfinding_path_index);
						
						var temp_ui_path_b_local_elevation = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_elevation, temp_selected_unit_pathfinding_path_index);
						
						// Check if Pathfinding Path Index is the First Path Index or Selected Unit is currently traversing the given Pathfinding Path Index
						if (temp_selected_unit_pathfinding_path_index == 0 or sub_object_selected_instance.pathfinding_path_index == temp_selected_unit_pathfinding_path_index)
						{
							// Find Celestial Unit's Normalized Local Vector and Elevation from Celestial Body's Sphere Center with their precalculated positioning variables from their Pathfinding Behaviour
							temp_ui_path_a_local_x = sub_object_selected_instance.pathfinding_position_x;
							temp_ui_path_a_local_y = sub_object_selected_instance.pathfinding_position_y;
							temp_ui_path_a_local_z = sub_object_selected_instance.pathfinding_position_z;
							
							temp_ui_path_a_local_elevation = sub_object_selected_instance.pathfinding_position_elevation;
						}
						else
						{
							// Use Previous Pathfinding Path Index Position and Elevation Values
							temp_ui_path_a_local_x = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_x, temp_selected_unit_pathfinding_path_index - 1);
							temp_ui_path_a_local_y = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_y, temp_selected_unit_pathfinding_path_index - 1);
							temp_ui_path_a_local_z = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_z, temp_selected_unit_pathfinding_path_index - 1);
							
							temp_ui_path_a_local_elevation = ds_list_find_value(sub_object_selected_instance.pathfinding_path.position_elevation, temp_selected_unit_pathfinding_path_index - 1);
						}
						
						// Find Selected Unit's Pathfinding Path World Positions
						if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet)
						{
							// If the Celestial Object is a Planet, the Elevation must be equal to or higher than the Planet's Ocean Elevation Value
							temp_ui_path_a_local_elevation = max(temp_ui_path_a_local_elevation, temp_celestial_object_instance.ocean_elevation);
							temp_ui_path_b_local_elevation = max(temp_ui_path_b_local_elevation, temp_celestial_object_instance.ocean_elevation);
						}
						
						var temp_ui_path_a_elevation = temp_celestial_object_instance.radius + (temp_ui_path_a_local_elevation * temp_celestial_object_instance.elevation);
						var temp_ui_path_b_elevation = temp_celestial_object_instance.radius + (temp_ui_path_b_local_elevation * temp_celestial_object_instance.elevation);
						
						var temp_ui_path_a_world_position_x = temp_ui_path_a_elevation * (temp_ui_path_a_local_x * temp_celestial_obj_rotation_matrix[0] + temp_ui_path_a_local_y * temp_celestial_obj_rotation_matrix[4] + temp_ui_path_a_local_z * temp_celestial_obj_rotation_matrix[8]);
						var temp_ui_path_a_world_position_y = temp_ui_path_a_elevation * (temp_ui_path_a_local_x * temp_celestial_obj_rotation_matrix[1] + temp_ui_path_a_local_y * temp_celestial_obj_rotation_matrix[5] + temp_ui_path_a_local_z * temp_celestial_obj_rotation_matrix[9]);
						var temp_ui_path_a_world_position_z = temp_ui_path_a_elevation * (temp_ui_path_a_local_x * temp_celestial_obj_rotation_matrix[2] + temp_ui_path_a_local_y * temp_celestial_obj_rotation_matrix[6] + temp_ui_path_a_local_z * temp_celestial_obj_rotation_matrix[10]);
						
						var temp_ui_path_b_world_position_x = temp_ui_path_b_elevation * (temp_ui_path_b_local_x * temp_celestial_obj_rotation_matrix[0] + temp_ui_path_b_local_y * temp_celestial_obj_rotation_matrix[4] + temp_ui_path_b_local_z * temp_celestial_obj_rotation_matrix[8]);
						var temp_ui_path_b_world_position_y = temp_ui_path_b_elevation * (temp_ui_path_b_local_x * temp_celestial_obj_rotation_matrix[1] + temp_ui_path_b_local_y * temp_celestial_obj_rotation_matrix[5] + temp_ui_path_b_local_z * temp_celestial_obj_rotation_matrix[9]);
						var temp_ui_path_b_world_position_z = temp_ui_path_b_elevation * (temp_ui_path_b_local_x * temp_celestial_obj_rotation_matrix[2] + temp_ui_path_b_local_y * temp_celestial_obj_rotation_matrix[6] + temp_ui_path_b_local_z * temp_celestial_obj_rotation_matrix[10]);
						
						temp_ui_path_a_world_position_x += temp_celestial_object_instance.x;
						temp_ui_path_a_world_position_y += temp_celestial_object_instance.y;
						temp_ui_path_a_world_position_z += temp_celestial_object_instance.z;
						
						temp_ui_path_b_world_position_x += temp_celestial_object_instance.x;
						temp_ui_path_b_world_position_y += temp_celestial_object_instance.y;
						temp_ui_path_b_world_position_z += temp_celestial_object_instance.z;
						
						// Find Selected Unit's Pathfinding Path Screen Positions
						var temp_ui_path_a_screen_position = world_position_to_screen_position(temp_ui_path_a_world_position_x, temp_ui_path_a_world_position_y, temp_ui_path_a_world_position_z, camera_view_matrix, camera_projection_matrix);
						var temp_ui_path_b_screen_position = world_position_to_screen_position(temp_ui_path_b_world_position_x, temp_ui_path_b_world_position_y, temp_ui_path_b_world_position_z, camera_view_matrix, camera_projection_matrix);
						
						// Find Selected Unit's Pathfinding Path Depths from Render Camera
						var temp_ui_path_a_vx = temp_ui_path_a_world_position_x - temp_render_start_x;
						var temp_ui_path_a_vy = temp_ui_path_a_world_position_y - temp_render_start_y;
						var temp_ui_path_a_vz = temp_ui_path_a_world_position_z - temp_render_start_z;
						
						var temp_ui_path_a_projection_scalar = dot_product_3d(temp_ui_path_a_vx, temp_ui_path_a_vy, temp_ui_path_a_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
						var temp_ui_path_a_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_ui_path_a_projection_scalar) - temp_celestial_object_depth;
						
						var temp_ui_path_b_vx = temp_ui_path_b_world_position_x - temp_render_start_x;
						var temp_ui_path_b_vy = temp_ui_path_b_world_position_y - temp_render_start_y;
						var temp_ui_path_b_vz = temp_ui_path_b_world_position_z - temp_render_start_z;
						
						var temp_ui_path_b_projection_scalar = dot_product_3d(temp_ui_path_b_vx, temp_ui_path_b_vy, temp_ui_path_b_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
						var temp_ui_path_b_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_ui_path_b_projection_scalar) - temp_celestial_object_depth;
						
						// Calculate Selected Unit's Pathfinding Path Alpha Transparencies
						var temp_ui_path_point_a_alpha = inverse_lerp(temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_end, temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_start, temp_ui_path_a_depth);
						var temp_ui_path_point_b_alpha = inverse_lerp(temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_end, temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_start, temp_ui_path_b_depth);
						
						// Index Selected Unit's Movement Path UI Depth Sorting Entry Data
						array_push(selected_unit_movement_path_depth_sorting_index_array, selected_unit_movement_path_entries);
						array_push(selected_unit_movement_path_depth_sorting_depth_array, lerp(temp_ui_path_a_depth, temp_ui_path_b_depth, 0.5));
						
						// Index Selected Unit's Movement Path UI Point Positions
						array_push(selected_unit_movement_path_point_a_position_x_array, temp_ui_path_a_screen_position[0]);
						array_push(selected_unit_movement_path_point_a_position_y_array, temp_ui_path_a_screen_position[1]);
						
						array_push(selected_unit_movement_path_point_b_position_x_array, temp_ui_path_b_screen_position[0]);
						array_push(selected_unit_movement_path_point_b_position_y_array, temp_ui_path_b_screen_position[1]);
						
						// Index Selected Unit's Movement Path UI Point Alpha Transparencies
						array_push(selected_unit_movement_path_point_a_alpha_array, temp_ui_path_point_a_alpha * temp_ui_path_point_a_alpha * temp_ui_path_point_a_alpha * temp_ui_path_point_a_alpha * temp_ui_path_point_a_alpha * temp_ui_path_point_a_alpha);
						array_push(selected_unit_movement_path_point_b_alpha_array, temp_ui_path_point_b_alpha * temp_ui_path_point_b_alpha * temp_ui_path_point_b_alpha * temp_ui_path_point_b_alpha * temp_ui_path_point_b_alpha * temp_ui_path_point_b_alpha);
						
						// Delete Unused Arrays
						array_resize(temp_ui_path_a_screen_position, 0);
						array_resize(temp_ui_path_b_screen_position, 0);
						
						// Increment Selected Unit's Movement Path Entries Count
						selected_unit_movement_path_entries++;
						
						// Increment Selected Unit's Pathfinding Path Index
						temp_selected_unit_pathfinding_path_index++;
					}
					
					// Check Toggle UI if Selected Unit's Pathfinding Path has One or More Entries
					selected_unit_movement_path_ui = selected_unit_movement_path_entries > 0;
					
					// Depth Sort Selected Unit's Pathfinding Path UI Entries
					if (selected_unit_movement_path_entries > 1)
					{
						array_sort(selected_unit_movement_path_depth_sorting_index_array, selected_unit_movement_path_render_depth_sort);
					}
					break;
				default:
					break;
			}
		}
	}
	else if (instance_exists(temp_celestial_object_instance.orbit_parent_instance) and temp_celestial_object_instance.orbit_parent_instance == camera_observing_instance)
	{
		// Celestial Object is in orbit of a Celestial Object being Inspected
		if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet and temp_celestial_object_instance.orbit_parent_instance.celestial_object_type == CelestialObjectType.Planet)
		{
			// Both the Celestial Object and the Orbit Parent Celestial Object being Inspected are Planets - Render Sub Object Layers
			temp_celestial_object_instance.sub_objects_render_enabled = true;
		}
	}
	
	// Perform Celestial Object's Sub Objects Depth Sorting Behaviour
	if (temp_celestial_object_instance.sub_objects_render_enabled)
	{
		// Reset Celestial Simulator Render Depth Sorting Arrays
		array_resize(sub_objects_back_render_depth_sorting_index_array, 0);
		array_resize(sub_objects_back_render_depth_sorting_depth_array, 0);
		
		array_resize(sub_objects_front_render_depth_sorting_index_array, 0);
		array_resize(sub_objects_front_render_depth_sorting_depth_array, 0);
		
		// Reset Celestial Object Render Depth Sorting Arrays
		array_resize(temp_celestial_object_instance.sub_objects_back_layer_index_array, 0);
		array_resize(temp_celestial_object_instance.sub_objects_back_layer_depth_array, 0);
		array_resize(temp_celestial_object_instance.sub_objects_back_layer_instance_array, 0);
	
		array_resize(temp_celestial_object_instance.sub_objects_front_layer_index_array, 0);
		array_resize(temp_celestial_object_instance.sub_objects_front_layer_depth_array, 0);
		array_resize(temp_celestial_object_instance.sub_objects_front_layer_instance_array, 0);
		
		// Establish Empty Sub Object Count
		var temp_sub_object_back_layer_count = 0;
		var temp_sub_object_front_layer_count = 0;
		
		#region Unit Depth Calculation
		// Celestial Object's Unit Depth Sorting Behaviour
		var temp_unit_index = 0;
		var temp_unit_count = array_length(temp_celestial_object_instance.units);
		
		repeat (temp_unit_count)
		{
			// Find Celestial Unit's Instance
			var temp_unit_instance = temp_celestial_object_instance.units[temp_unit_index];
			
			// Set Celestial Unit's Color based on Faction
			temp_unit_instance.image_blend = instance_exists(temp_unit_instance.unit_faction) ? temp_unit_instance.unit_faction.faction_color : temp_unit_instance.image_blend;
			
			// Establish Unit Local Vector and Elevation Variables
			var temp_unit_local_x, temp_unit_local_y, temp_unit_local_z, temp_unit_elevation;
			
			// Check if Pathfinding is Enabled or Unit's Celestial Body Pathfinding Node Index is Valid
			if (!temp_celestial_object_instance.pathfinding_enabled)
			{
				// Find Vertical Sphere Vector
				var temp_unit_atan_value = (0.5 - temp_unit_instance.local_position_u) * 2 * pi;
				var temp_unit_asin_value = (0.5 - temp_unit_instance.local_position_v) * pi;
				temp_unit_local_y = -sin(temp_unit_asin_value);
				
				// Find Horizontal and Forwards Sphere Vectors
				var temp_unit_sphere_horizontal_radius = sqrt(1.0 - temp_unit_local_y * temp_unit_local_y);
				temp_unit_local_x = temp_unit_sphere_horizontal_radius * -sin(temp_unit_atan_value);
				temp_unit_local_z = temp_unit_sphere_horizontal_radius * -cos(temp_unit_atan_value);
				
				// Set Default Sphere Elevation
				temp_unit_elevation = 1.0;
			}
			else
			{
				// Find Celestial Unit's Normalized Local Vector and Elevation from Celestial Body's Sphere Center with their Pathfinding positioning variables
				temp_unit_local_x = temp_unit_instance.pathfinding_position_x;
				temp_unit_local_y = temp_unit_instance.pathfinding_position_y;
				temp_unit_local_z = temp_unit_instance.pathfinding_position_z;
				temp_unit_elevation = temp_unit_instance.pathfinding_position_elevation;
			}
			
			// Find Celestial Unit's Elevation from the Celestial Body's Sphere Center
			if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet)
			{
				// If the Celestial Object is a Planet, the Elevation must be equal to or higher than the Planet's Ocean Elevation Value
				temp_unit_elevation = max(temp_unit_elevation, temp_celestial_object_instance.ocean_elevation);
			}
			
			temp_unit_elevation = temp_celestial_object_instance.radius + (temp_unit_elevation * temp_celestial_object_instance.elevation);
			
			// Find Celestial Unit's World Position
			temp_unit_instance.world_position_x = temp_unit_elevation * (temp_unit_local_x * temp_celestial_obj_rotation_matrix[0] + temp_unit_local_y * temp_celestial_obj_rotation_matrix[4] + temp_unit_local_z * temp_celestial_obj_rotation_matrix[8]) + temp_celestial_object_instance.x;
			temp_unit_instance.world_position_y = temp_unit_elevation * (temp_unit_local_x * temp_celestial_obj_rotation_matrix[1] + temp_unit_local_y * temp_celestial_obj_rotation_matrix[5] + temp_unit_local_z * temp_celestial_obj_rotation_matrix[9]) + temp_celestial_object_instance.y;
			temp_unit_instance.world_position_z = temp_unit_elevation * (temp_unit_local_x * temp_celestial_obj_rotation_matrix[2] + temp_unit_local_y * temp_celestial_obj_rotation_matrix[6] + temp_unit_local_z * temp_celestial_obj_rotation_matrix[10]) + temp_celestial_object_instance.z;
			
			// Find Celestial Unit's Screen Position and set the Celestial Unit Instance's Position to their Converted World Position to Screen Coordinates
			var temp_unit_screen_position = world_position_to_screen_position(temp_unit_instance.world_position_x, temp_unit_instance.world_position_y, temp_unit_instance.world_position_z, camera_view_matrix, camera_projection_matrix);
			
			temp_unit_instance.x = temp_unit_screen_position[0];
			temp_unit_instance.y = temp_unit_screen_position[1] + sub_object_unit_vertical_offset;
			
			// Find Celestial Unit's Depth from Render Camera
			var temp_unit_vx = temp_unit_instance.world_position_x - temp_render_start_x;
			var temp_unit_vy = temp_unit_instance.world_position_y - temp_render_start_y;
			var temp_unit_vz = temp_unit_instance.world_position_z - temp_render_start_z;
			
			var temp_unit_projection_scalar = dot_product_3d(temp_unit_vx, temp_unit_vy, temp_unit_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
			var temp_unit_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_unit_projection_scalar) - temp_celestial_object_depth;
			
			temp_unit_instance.world_depth = temp_unit_depth;
			
			// Check if Unit's Depth is in front of the Celestial Body or behind the Celestial Body
			if (temp_unit_depth < 0)
			{
				// Index Celestial Unit's Index and Depth into Celestial Object's Sub Object Front Layer Render Depth Sorting Arrays
				array_push(sub_objects_front_render_depth_sorting_index_array, temp_sub_object_front_layer_count);
				array_push(sub_objects_front_render_depth_sorting_depth_array, temp_unit_depth + global_sub_objects_unit_depth_offset);
				
				// Index Celestial Unit's Instance and Depth into Celestial Object's Sub Object Front Layer Instance and Depth Arrays
				array_push(temp_celestial_object_instance.sub_objects_front_layer_instance_array, temp_unit_instance);
				array_push(temp_celestial_object_instance.sub_objects_front_layer_depth_array, temp_unit_depth + global_sub_objects_unit_depth_offset);
				
				// Increment Sub Object Front Layer Count Index
				temp_sub_object_front_layer_count++;
				
				// Perform Celestial Unit's Battle Behaviour
				if (temp_unit_instance.engaged_in_battle and temp_unit_instance.emotion_battle_popup_timer > 0)
				{
					// Decrement Celestial Unit's Engaged in Battle Popup Timer
					temp_unit_instance.emotion_battle_popup_timer -= frame_delta;
				}
				
				// Perform Celestial Unit's Animation Behaviour
				switch (temp_unit_instance.unit_behaviour)
				{
					case CelestialUnitBehaviourType.Retreat:
					case CelestialUnitBehaviourType.Avoid:
						// Calculate Unit's Retreat Emotion Animation Behaviour
						temp_unit_instance.emotion_sprite_index = temp_unit_instance.emotion_retreat_sprite;
						temp_unit_instance.emotion_draw_image_index += temp_unit_instance.emotion_retreat_image_spd * frame_delta;
						temp_unit_instance.emotion_draw_image_index = temp_unit_instance.emotion_draw_image_index mod sprite_get_number(temp_unit_instance.emotion_retreat_sprite);
						temp_unit_instance.emotion_image_index = max(floor(temp_unit_instance.emotion_draw_image_index), 0);
						break;
					default:
						// Reset Unit's Emotion Animation Behaviour
						temp_unit_instance.emotion_sprite_index = -1;
						break;
				}
			}
			
			// Delete Unused Array
			array_resize(temp_unit_screen_position, 0);
			
			// Increment Celestial Unit Index
			temp_unit_index++;
		}
		#endregion
		
		#region City Depth Calculation
		// Celestial Object's City Depth Sorting Behaviour
		var temp_city_index = 0;
		var temp_city_count = array_length(temp_celestial_object_instance.cities);
		
		repeat (temp_city_count)
		{
			// Find Celestial City's Instance
			var temp_city_instance = temp_celestial_object_instance.cities[temp_city_index];
			
			// Establish City Local Vector and Elevation Variables
			var temp_city_local_x, temp_city_local_y, temp_city_local_z, temp_city_elevation;
			
			// Check if Pathfinding is Enabled or City's Celestial Body Pathfinding Node Index is Valid
			if (!temp_celestial_object_instance.pathfinding_enabled)
			{
				// Find Vertical Sphere Vector
				var temp_city_atan_value = (0.5 - temp_city_instance.local_position_u) * 2 * pi;
				var temp_city_asin_value = (0.5 - temp_city_instance.local_position_v) * pi;
				temp_city_local_y = -sin(temp_city_asin_value);
				
				// Find Horizontal and Forwards Sphere Vectors
				var temp_city_sphere_horizontal_radius = sqrt(1.0 - temp_city_local_y * temp_city_local_y);
				temp_city_local_x = temp_city_sphere_horizontal_radius * -sin(temp_city_atan_value);
				temp_city_local_z = temp_city_sphere_horizontal_radius * -cos(temp_city_atan_value);
				
				// Set Default Sphere Elevation
				temp_city_elevation = 1.0;
			}
			else
			{
				// Find Celestial City's Normalized Local Vector from Celestial Body's Sphere Center with their Pathfinding Node Index
				temp_city_local_x = temp_celestial_object_instance.pathfinding_node_x_array[temp_city_instance.pathfinding_node_index];
				temp_city_local_y = temp_celestial_object_instance.pathfinding_node_y_array[temp_city_instance.pathfinding_node_index];
				temp_city_local_z = temp_celestial_object_instance.pathfinding_node_z_array[temp_city_instance.pathfinding_node_index];
				
				// Find Celestial City's Elevation from Celestial Body's Sphere Center with their Pathfinding Node Index
				temp_city_elevation = temp_celestial_object_instance.pathfinding_node_elevation_array[temp_city_instance.pathfinding_node_index];
				
				// Update Local UV Position
				temp_city_instance.local_position_u = temp_celestial_object_instance.pathfinding_node_u_array[temp_city_instance.pathfinding_node_index];
				temp_city_instance.local_position_v = temp_celestial_object_instance.pathfinding_node_v_array[temp_city_instance.pathfinding_node_index];
			}
			
			// Find Celestial City's Elevation from the Celestial Body's Sphere Center
			if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet)
			{
				// If the Celestial Object is a Planet, the Elevation must be equal to or higher than the Planet's Ocean Elevation Value
				temp_city_elevation = max(temp_city_elevation, temp_celestial_object_instance.ocean_elevation);
			}
			
			temp_city_elevation = temp_celestial_object_instance.radius + (temp_city_elevation * temp_celestial_object_instance.elevation);
			
			// Find Celestial City's World Position
			temp_city_instance.world_position_x = temp_city_elevation * (temp_city_local_x * temp_celestial_obj_rotation_matrix[0] + temp_city_local_y * temp_celestial_obj_rotation_matrix[4] + temp_city_local_z * temp_celestial_obj_rotation_matrix[8]) + temp_celestial_object_instance.x;
			temp_city_instance.world_position_y = temp_city_elevation * (temp_city_local_x * temp_celestial_obj_rotation_matrix[1] + temp_city_local_y * temp_celestial_obj_rotation_matrix[5] + temp_city_local_z * temp_celestial_obj_rotation_matrix[9]) + temp_celestial_object_instance.y;
			temp_city_instance.world_position_z = temp_city_elevation * (temp_city_local_x * temp_celestial_obj_rotation_matrix[2] + temp_city_local_y * temp_celestial_obj_rotation_matrix[6] + temp_city_local_z * temp_celestial_obj_rotation_matrix[10]) + temp_celestial_object_instance.z;
			
			// Find Celestial City's Screen Position and set the Celestial City Instance's Position to their Converted World Position to Screen Coordinates
			var temp_city_screen_position = world_position_to_screen_position(temp_city_instance.world_position_x, temp_city_instance.world_position_y, temp_city_instance.world_position_z, camera_view_matrix, camera_projection_matrix);
			
			temp_city_instance.x = temp_city_screen_position[0];
			temp_city_instance.y = temp_city_screen_position[1];
			
			// Find Celestial City's Depth from Render Camera
			var temp_city_vx = temp_city_instance.world_position_x - temp_render_start_x;
			var temp_city_vy = temp_city_instance.world_position_y - temp_render_start_y;
			var temp_city_vz = temp_city_instance.world_position_z - temp_render_start_z;
			
			var temp_city_projection_scalar = dot_product_3d(temp_city_vx, temp_city_vy, temp_city_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
			var temp_city_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_city_projection_scalar) - temp_celestial_object_depth;
			
			temp_city_instance.world_depth = temp_city_depth;
			
			// Check if City's Depth is in front of the Celestial Body or behind the Celestial Body
			if (temp_city_depth < 0)
			{
				// Index Celestial City's Index and Depth into Celestial Object's Sub Object Front Layer Render Depth Sorting Arrays
				array_push(sub_objects_front_render_depth_sorting_index_array, temp_sub_object_front_layer_count);
				array_push(sub_objects_front_render_depth_sorting_depth_array, temp_city_depth + global_sub_objects_city_depth_offset);
				
				// Index Celestial City's Instance and Depth into Celestial Object's Sub Object Front Layer Instance and Depth Arrays
				array_push(temp_celestial_object_instance.sub_objects_front_layer_instance_array, temp_city_instance);
				array_push(temp_celestial_object_instance.sub_objects_front_layer_depth_array, temp_city_depth + global_sub_objects_city_depth_offset);
				
				// Increment Sub Object Front Layer Count Index
				temp_sub_object_front_layer_count++;
			}
			
			// Delete Unused Array
			array_resize(temp_city_screen_position, 0);
			
			// Increment Celestial City Index
			temp_city_index++;
		}
		#endregion
		
		#region Satellite Depth Calculation
		// Celestial Object's Satellite Depth Sorting Behaviour
		var temp_satellite_index = 0;
		var temp_satellite_count = array_length(temp_celestial_object_instance.satellites);
		
		repeat (temp_satellite_count)
		{
			// Find Celestial Satellite's Instance
			var temp_satellite_instance = temp_celestial_object_instance.satellites[temp_satellite_index];
			
			// Establish Satellite Local Vector and Elevation Variables
			var temp_satellite_local_x, temp_satellite_local_y, temp_satellite_local_z, temp_satellite_elevation;
			
			// Check if Pathfinding is Enabled or Satellite's Celestial Body Pathfinding Node Index is Valid
			if (!temp_celestial_object_instance.pathfinding_enabled)
			{
				// Find Vertical Sphere Vector
				var temp_satellite_atan_value = (0.5 - temp_satellite_instance.local_position_u) * 2 * pi;
				var temp_satellite_asin_value = (0.5 - temp_satellite_instance.local_position_v) * pi;
				temp_satellite_local_y = -sin(temp_satellite_asin_value);
				
				// Find Horizontal and Forwards Sphere Vectors
				var temp_satellite_sphere_horizontal_radius = sqrt(1.0 - temp_satellite_local_y * temp_satellite_local_y);
				temp_satellite_local_x = temp_satellite_sphere_horizontal_radius * -sin(temp_satellite_atan_value);
				temp_satellite_local_z = temp_satellite_sphere_horizontal_radius * -cos(temp_satellite_atan_value);
				
				// Set Default Sphere Elevation
				temp_satellite_elevation = 1.0;
			}
			else
			{
				// Find Celestial Satellite's Normalized Local Vector from Celestial Body's Sphere Center
				temp_satellite_local_x = temp_celestial_object_instance.pathfinding_node_x_array[temp_satellite_instance.pathfinding_node_index];
				temp_satellite_local_y = temp_celestial_object_instance.pathfinding_node_y_array[temp_satellite_instance.pathfinding_node_index];
				temp_satellite_local_z = temp_celestial_object_instance.pathfinding_node_z_array[temp_satellite_instance.pathfinding_node_index];
				
				// Find Celestial Satellite's Elevation from Celestial Body's Sphere Center with their Pathfinding Node Index
				temp_satellite_elevation = temp_celestial_object_instance.pathfinding_node_elevation_array[temp_satellite_instance.pathfinding_node_index];
				
				// Update Local UV Position
				temp_satellite_instance.local_position_u = temp_celestial_object_instance.pathfinding_node_u_array[temp_satellite_instance.pathfinding_node_index];
				temp_satellite_instance.local_position_v = temp_celestial_object_instance.pathfinding_node_v_array[temp_satellite_instance.pathfinding_node_index];
			}
			
			// Find Celestial Satellite's Elevation from the Celestial Body's Sphere Center
			if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet)
			{
				// If the Celestial Object is a Planet, the Elevation must be equal to or higher than the Planet's Ocean Elevation Value
				temp_satellite_elevation = max(temp_satellite_elevation, temp_celestial_object_instance.ocean_elevation);
			}
			
			temp_satellite_elevation = temp_celestial_object_instance.radius + (temp_satellite_elevation * temp_celestial_object_instance.elevation) + temp_satellite_instance.satellite_elevation;
			
			// Find Celestial Satellite's Local Position
			var temp_satellite_local_position_x = temp_satellite_local_x * temp_celestial_obj_rotation_matrix[0] + temp_satellite_local_y * temp_celestial_obj_rotation_matrix[4] + temp_satellite_local_z * temp_celestial_obj_rotation_matrix[8];
			var temp_satellite_local_position_y = temp_satellite_local_x * temp_celestial_obj_rotation_matrix[1] + temp_satellite_local_y * temp_celestial_obj_rotation_matrix[5] + temp_satellite_local_z * temp_celestial_obj_rotation_matrix[9];
			var temp_satellite_local_position_z = temp_satellite_local_x * temp_celestial_obj_rotation_matrix[2] + temp_satellite_local_y * temp_celestial_obj_rotation_matrix[6] + temp_satellite_local_z * temp_celestial_obj_rotation_matrix[10];
			
			// Find Celestial Satellite's World Position
			temp_satellite_instance.world_position_x = temp_satellite_elevation * temp_satellite_local_position_x + temp_celestial_object_instance.x;
			temp_satellite_instance.world_position_y = temp_satellite_elevation * temp_satellite_local_position_y + temp_celestial_object_instance.y;
			temp_satellite_instance.world_position_z = temp_satellite_elevation * temp_satellite_local_position_z + temp_celestial_object_instance.z;
			
			// Find Celestial Satellite's Screen Position and set the Celestial Satellite Instance's Position to their Converted World Position to Screen Coordinates
			var temp_satellite_screen_position = world_position_to_screen_position(temp_satellite_instance.world_position_x, temp_satellite_instance.world_position_y, temp_satellite_instance.world_position_z, camera_view_matrix, camera_projection_matrix);
			
			temp_satellite_instance.x = temp_satellite_screen_position[0];
			temp_satellite_instance.y = temp_satellite_screen_position[1];
			
			// Find Celestial Satellite's Depth from Render Camera
			var temp_satellite_vx = temp_satellite_instance.world_position_x - temp_render_start_x;
			var temp_satellite_vy = temp_satellite_instance.world_position_y - temp_render_start_y;
			var temp_satellite_vz = temp_satellite_instance.world_position_z - temp_render_start_z;
			
			var temp_satellite_projection_scalar = dot_product_3d(temp_satellite_vx, temp_satellite_vy, temp_satellite_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
			var temp_satellite_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_satellite_projection_scalar) - temp_celestial_object_depth;
			
			temp_satellite_instance.world_depth = temp_satellite_depth;
			
			// Check if Satellite's Depth is in front of the Celestial Body or behind the Celestial Body
			if (temp_satellite_depth < temp_celestial_object_instance.render_depth_radius * -0.25)
			{
				// Index Celestial Satellite's Index and Depth into Celestial Object's Sub Object Front Layer Render Depth Sorting Arrays
				array_push(sub_objects_front_render_depth_sorting_index_array, temp_sub_object_front_layer_count);
				array_push(sub_objects_front_render_depth_sorting_depth_array, temp_satellite_depth);
				
				// Index Celestial Satellite's Instance and Depth into Celestial Object's Sub Object Front Layer Instance and Depth Arrays
				array_push(temp_celestial_object_instance.sub_objects_front_layer_instance_array, temp_satellite_instance);
				array_push(temp_celestial_object_instance.sub_objects_front_layer_depth_array, temp_satellite_depth);
				
				// Increment Sub Object Front Layer Count Index
				temp_sub_object_front_layer_count++;
			}
			else
			{
				// Index Celestial Satellite's Index and Depth into Celestial Object's Sub Object Back Layer Render Depth Sorting Arrays
				array_push(sub_objects_back_render_depth_sorting_index_array, temp_sub_object_back_layer_count);
				array_push(sub_objects_back_render_depth_sorting_depth_array, temp_satellite_depth);
				
				// Index Celestial Satellite's Instance and Depth into Celestial Object's Sub Object Back Layer Instance and Depth Arrays
				array_push(temp_celestial_object_instance.sub_objects_back_layer_instance_array, temp_satellite_instance);
				array_push(temp_celestial_object_instance.sub_objects_back_layer_depth_array, temp_satellite_depth);
				
				// Increment Sub Object Back Layer Count Index
				temp_sub_object_back_layer_count++;
			}
			
			// Delete Unused Array
			array_resize(temp_satellite_screen_position, 0);
			
			// Increment Celestial Satellite Index
			temp_satellite_index++;
		}
		#endregion
		
		#region Battle Depth Calculation
		// Clear Battle Unit Connection UI Arrays
		if (temp_celestial_object_instance.battle_unit_connection_entries > 0)
		{
			array_resize(temp_celestial_object_instance.battle_unit_connection_depth_sorting_index_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_depth_sorting_depth_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_a_position_x_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_a_position_y_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_a_alpha_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_b_position_x_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_b_position_y_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_point_b_alpha_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_thickness_array, 0);
			array_resize(temp_celestial_object_instance.battle_unit_connection_draw_drop_shadow_array, 0);
		}
		
		// Reset Battle Unit Connection Entries Count
		temp_celestial_object_instance.battle_unit_connection_entries = 0;
		
		// Celestial Object's Battle Depth Sorting Behaviour
		var temp_battle_index = 0;
		var temp_battle_count = array_length(temp_celestial_object_instance.battles);
		
		repeat (temp_battle_count)
		{
			// Find Celestial Battle's Instance
			var temp_battle_instance = temp_celestial_object_instance.battles[temp_battle_index];
			
			// Establish Battle Local Vector and Elevation Variables
			var temp_battle_local_x = temp_battle_instance.battle_x;
			var temp_battle_local_y = temp_battle_instance.battle_y;
			var temp_battle_local_z = temp_battle_instance.battle_z;
			var temp_battle_elevation = temp_battle_instance.battle_elevation;
			
			// Find Celestial Battle's Elevation from the Celestial Body's Sphere Center
			if (temp_celestial_object_instance.celestial_object_type == CelestialObjectType.Planet)
			{
				// If the Celestial Object is a Planet, the Elevation must be equal to or higher than the Planet's Ocean Elevation Value
				temp_battle_elevation = max(temp_battle_elevation, temp_celestial_object_instance.ocean_elevation);
			}
			
			temp_battle_elevation = temp_celestial_object_instance.radius + (temp_battle_elevation * temp_celestial_object_instance.elevation);
			
			// Find the Celestial Battle's Local Position from the Celestial Body's Sphere Center
			var temp_battle_local_position_x = temp_battle_local_x * temp_celestial_obj_rotation_matrix[0] + temp_battle_local_y * temp_celestial_obj_rotation_matrix[4] + temp_battle_local_z * temp_celestial_obj_rotation_matrix[8];
			var temp_battle_local_position_y = temp_battle_local_x * temp_celestial_obj_rotation_matrix[1] + temp_battle_local_y * temp_celestial_obj_rotation_matrix[5] + temp_battle_local_z * temp_celestial_obj_rotation_matrix[9];
			var temp_battle_local_position_z = temp_battle_local_x * temp_celestial_obj_rotation_matrix[2] + temp_battle_local_y * temp_celestial_obj_rotation_matrix[6] + temp_battle_local_z * temp_celestial_obj_rotation_matrix[10];
			
			// Find Celestial Battle's Grounded World Position
			var temp_battle_grounded_world_position_x = temp_battle_elevation * temp_battle_local_position_x + temp_celestial_object_instance.x;
			var temp_battle_grounded_world_position_y = temp_battle_elevation * temp_battle_local_position_y + temp_celestial_object_instance.y;
			var temp_battle_grounded_world_position_z = temp_battle_elevation * temp_battle_local_position_z + temp_celestial_object_instance.z;
			
			// Find Celestial Battle's Grounded Screen Position and set the Celestial Battle Instance's Position to their Converted World Position to Screen Coordinates
			var temp_battle_grounded_screen_position = world_position_to_screen_position(temp_battle_grounded_world_position_x, temp_battle_grounded_world_position_y, temp_battle_grounded_world_position_z, camera_view_matrix, camera_projection_matrix);
			
			// Add the Battle's Surface Elevation to the Battle's Elevation
			temp_battle_elevation += temp_battle_instance.battle_surface_elevation;
			
			// Find Celestial Battle's World Position
			temp_battle_instance.world_position_x = temp_battle_elevation * temp_battle_local_position_x + temp_celestial_object_instance.x;
			temp_battle_instance.world_position_y = temp_battle_elevation * temp_battle_local_position_y + temp_celestial_object_instance.y;
			temp_battle_instance.world_position_z = temp_battle_elevation * temp_battle_local_position_z + temp_celestial_object_instance.z;
			
			// Find Celestial Battle's Screen Position and set the Celestial Battle Instance's Position to their Converted World Position to Screen Coordinates
			var temp_battle_screen_position = world_position_to_screen_position(temp_battle_instance.world_position_x, temp_battle_instance.world_position_y, temp_battle_instance.world_position_z, camera_view_matrix, camera_projection_matrix);
			
			temp_battle_instance.x = temp_battle_screen_position[0];
			temp_battle_instance.y = temp_battle_screen_position[1];
			
			// Find Celestial Battle's Depth from Render Camera
			var temp_battle_vx = temp_battle_instance.world_position_x - temp_render_start_x;
			var temp_battle_vy = temp_battle_instance.world_position_y - temp_render_start_y;
			var temp_battle_vz = temp_battle_instance.world_position_z - temp_render_start_z;
			
			var temp_battle_projection_scalar = dot_product_3d(temp_battle_vx, temp_battle_vy, temp_battle_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
			var temp_battle_depth = lerp(camera_z_near + camera_z_near_depth_overpass, camera_z_far, temp_battle_projection_scalar) - temp_celestial_object_depth;
			
			temp_battle_instance.world_depth = temp_battle_depth;
			
			// Check if Battle's Depth is in front of the Celestial Body or behind the Celestial Body
			if (temp_battle_depth < 0)
			{
				// Index Celestial Battle's Index and Depth into Celestial Object's Sub Object Front Layer Render Depth Sorting Arrays
				array_push(sub_objects_front_render_depth_sorting_index_array, temp_sub_object_front_layer_count);
				array_push(sub_objects_front_render_depth_sorting_depth_array, temp_battle_depth + global_sub_objects_battle_depth_offset);
				
				// Index Celestial Battle's Instance and Depth into Celestial Object's Sub Object Front Layer Instance and Depth Arrays
				array_push(temp_celestial_object_instance.sub_objects_front_layer_instance_array, temp_battle_instance);
				array_push(temp_celestial_object_instance.sub_objects_front_layer_depth_array, temp_battle_depth + global_sub_objects_battle_depth_offset);
				
				// Increment Sub Object Front Layer Count Index
				temp_sub_object_front_layer_count++;
			}
			
			// Iterate through Battle's Celestial Units Array to create their Battle Unit Connections UI
			var temp_battle_unit_count = array_length(temp_battle_instance.battle_units);
			var temp_battle_unit_index = temp_battle_unit_count - 1;
			
			repeat (temp_battle_unit_count)
			{
				// Find Battle Celestial Unit Instance
				var temp_battle_unit_instance = temp_battle_instance.battle_units[temp_battle_unit_index];
				
				// Index the Battle Unit Connection Entry Index and Sorting Depth
				array_push(temp_celestial_object_instance.battle_unit_connection_depth_sorting_index_array, temp_celestial_object_instance.battle_unit_connection_entries);
				array_push(temp_celestial_object_instance.battle_unit_connection_depth_sorting_depth_array, lerp(temp_battle_instance.world_depth, temp_battle_unit_instance.world_depth, 0.5));
				
				// Index the Screen Position of the Battle's Unit Instance
				array_push(temp_celestial_object_instance.battle_unit_connection_point_a_position_x_array, temp_battle_unit_instance.x);
				array_push(temp_celestial_object_instance.battle_unit_connection_point_a_position_y_array, temp_battle_unit_instance.y - sub_object_unit_vertical_offset);
				
				// Index the Screen Position of the Celestial Battle
				array_push(temp_celestial_object_instance.battle_unit_connection_point_b_position_x_array, temp_battle_grounded_screen_position[0]);
				array_push(temp_celestial_object_instance.battle_unit_connection_point_b_position_y_array, temp_battle_grounded_screen_position[1]);
				
				// Calculate Battle Unit Connection's Alpha Transparencies
				var temp_battle_point_a_alpha = inverse_lerp(temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_end, temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_start, temp_battle_unit_instance.world_depth);
				var temp_battle_point_b_alpha = inverse_lerp(temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_end, temp_celestial_object_instance.render_depth_radius * global_render_path_depth_transparent_start, temp_battle_instance.world_depth);
				
				// Index Battle Unit Connection's Alpha Transparencies
				array_push(temp_celestial_object_instance.battle_unit_connection_point_a_alpha_array, temp_battle_point_a_alpha * temp_battle_point_a_alpha * temp_battle_point_a_alpha * temp_battle_point_a_alpha * temp_battle_point_a_alpha * temp_battle_point_a_alpha);
				array_push(temp_celestial_object_instance.battle_unit_connection_point_b_alpha_array, temp_battle_point_b_alpha * temp_battle_point_b_alpha * temp_battle_point_b_alpha * temp_battle_point_b_alpha * temp_battle_point_b_alpha * temp_battle_point_b_alpha);
				
				// Calculate and Index the Battle Unit Connection's Line Thickness as a ratio of the Unit's Dot Product Distance to the Battle
				var temp_battle_unit_dot_product = dot_product_3d
				(
					temp_battle_instance.sphere_vector_x, 
					temp_battle_instance.sphere_vector_y, 
					temp_battle_instance.sphere_vector_z, 
					temp_battle_unit_instance.sphere_vector_x, 
					temp_battle_unit_instance.sphere_vector_y, 
					temp_battle_unit_instance.sphere_vector_z
				);
				
				var temp_battle_point_thickness = 1 - ((1 - temp_battle_unit_dot_product) / (1 - temp_battle_instance.battle_far_collision_threshold));
				array_push(temp_celestial_object_instance.battle_unit_connection_thickness_array, clamp((temp_battle_point_thickness * 4) + 1, 1.5, 4));
				
				// Index the Battle Unit Connection's Draw Drop Shadow Toggle
				array_push(temp_celestial_object_instance.battle_unit_connection_draw_drop_shadow_array, temp_battle_unit_index == 0 ? true : false);
				
				// Increment Battle Unit Connection Entries
				temp_celestial_object_instance.battle_unit_connection_entries++;
				
				// Decrement Battle Unit Index
				temp_battle_unit_index--;
			}
			
			// Delete Unused Arrays
			array_resize(temp_battle_grounded_screen_position, 0);
			array_resize(temp_battle_screen_position, 0);
			
			// Increment Celestial Battle Index
			temp_battle_index++;
		}
		#endregion
		
		// Depth Sort Battle Unit Connection UI Entries
		if (temp_celestial_object_instance.battle_unit_connection_entries > 1)
		{
			battle_depth_sorting_celestial_object_instance = temp_celestial_object_instance;
			array_sort(temp_celestial_object_instance.battle_unit_connection_depth_sorting_index_array, battle_unit_connection_render_depth_sort);
		}
		
		// Sort Celestial Simulator's Sub Objects Back and Front Render Depth Sorting Arrays
		array_sort(sub_objects_back_render_depth_sorting_index_array, sub_objects_back_render_depth_sort);
		array_sort(sub_objects_front_render_depth_sorting_index_array, sub_objects_front_render_depth_sort);
		
		// Copy Depth Sorted Sub Objects Index Order to Celestial Object's Back and Front Sub Objects Index Arrays
		array_copy(temp_celestial_object_instance.sub_objects_back_layer_index_array, 0, sub_objects_back_render_depth_sorting_index_array, 0, temp_sub_object_back_layer_count);
		array_copy(temp_celestial_object_instance.sub_objects_front_layer_index_array, 0, sub_objects_front_render_depth_sorting_index_array, 0, temp_sub_object_front_layer_count);
	}
	
	// Celestial Object Type Depth Sorting Behaviour
	switch (temp_celestial_object_instance.celestial_object_type)
	{
		case CelestialObjectType.Planet:
			// Planet Sphere Shadows Behaviour
			var temp_planet_shadow_index = 0;
			
			// Iterate through all of the Planet's Sphere Shadows
			repeat (CelestialSimMaxShadows)
			{
				// Check if Sphere Shadow is Active
				if (temp_celestial_object_instance.sphere_shadow_exists[temp_planet_shadow_index])
				{
					// Check if Sphere Shadow's Instance exists
					if (!instance_exists(temp_celestial_object_instance.sphere_shadow_instance[temp_planet_shadow_index]))
					{
						// Set Sphere Shadow to be Inactive
						temp_celestial_object_instance.sphere_shadow_exists[temp_planet_shadow_index] = false;
					}
					else
					{
						// Update Sphere Shadow's Radius
						temp_celestial_object_instance.sphere_shadow_radius[temp_planet_shadow_index] = temp_celestial_object_instance.sphere_shadow_instance[temp_planet_shadow_index].radius;
						
						// Update Sphere Shadow's World Position
						temp_celestial_object_instance.sphere_shadow_position_x[temp_planet_shadow_index] = temp_celestial_object_instance.sphere_shadow_instance[temp_planet_shadow_index].x;
						temp_celestial_object_instance.sphere_shadow_position_y[temp_planet_shadow_index] = temp_celestial_object_instance.sphere_shadow_instance[temp_planet_shadow_index].y;
						temp_celestial_object_instance.sphere_shadow_position_z[temp_planet_shadow_index] = temp_celestial_object_instance.sphere_shadow_instance[temp_planet_shadow_index].z;
					}
				}
				
				// Increment Planet's Sphere Shadow Index
				temp_planet_shadow_index++;
			}
			
			// Planet Cloud Depth Sorting Behaviour
			if (temp_celestial_object_instance.clouds)
			{
				// Reset Celestial Simulator Clouds Render Depth Sorting Arrays
				array_resize(clouds_render_depth_sorting_index_array, 0);
				array_resize(clouds_render_depth_sorting_depth_array, 0);
				
				// Reset Planet Cloud Depth Sorted Index Array
				array_resize(temp_celestial_object_instance.clouds_index_array, 0);
				
				// Reset Planet Cloud Rendering Lists
				ds_list_clear(temp_celestial_object_instance.clouds_render_u_list);
				ds_list_clear(temp_celestial_object_instance.clouds_render_v_list);
				ds_list_clear(temp_celestial_object_instance.clouds_render_height_list);
				ds_list_clear(temp_celestial_object_instance.clouds_render_radius_list);
				ds_list_clear(temp_celestial_object_instance.clouds_render_density_list);
				ds_list_clear(temp_celestial_object_instance.clouds_render_absorption_list);
				
				// Iterate through Planet's Clouds
				var temp_cloud_index = 0;
				var temp_cloud_count = 0;
				
				repeat (temp_celestial_object_instance.clouds_count)
				{
					// Find Cloud's Density
					var temp_cloud_density = temp_celestial_object_instance.clouds_density_array[temp_cloud_index];
					
					// Check if Cloud is Active
					if (temp_cloud_density > 0)
					{
						// Find Cloud's Absorption
						var temp_cloud_absorption = temp_celestial_object_instance.clouds_absorption_array[temp_cloud_index];
						
						// Find Cloud Height
						var temp_cloud_height = temp_celestial_object_instance.clouds_position_height_array[temp_cloud_index];
						
						// Find Cloud Rotation
						var temp_cloud_rotation = temp_celestial_object_instance.clouds_rotation_array[temp_cloud_index];
						
						// Find Cloud Sphere UV
						var temp_cloud_u = temp_celestial_object_instance.clouds_position_u_array[temp_cloud_index];
						var temp_cloud_v = temp_celestial_object_instance.clouds_position_v_array[temp_cloud_index];
						
						// Find Cloud Group's Individual Cloud Properties Nested Arrays
						var temp_cloud_group_radius_array = temp_celestial_object_instance.clouds_group_radius_array[temp_cloud_index];
						var temp_cloud_group_height_array = temp_celestial_object_instance.clouds_group_height_array[temp_cloud_index];
						var temp_cloud_group_bearing_array = temp_celestial_object_instance.clouds_group_bearing_array[temp_cloud_index];
						var temp_cloud_group_distance_array = temp_celestial_object_instance.clouds_group_distance_array[temp_cloud_index];
						
						// Iterate through Cloud Group's Individual Clouds
						var temp_cloud_individual_index = 0;
						
						repeat (temp_celestial_object_instance.clouds_group_count_array[temp_cloud_index])
						{
							// Find Individual Cloud's Properties from Nested Arrays
							var temp_cloud_individual_radius = temp_cloud_group_radius_array[temp_cloud_individual_index];
							var temp_cloud_individual_height = temp_cloud_height + temp_cloud_group_height_array[temp_cloud_individual_index];
							var temp_cloud_individual_bearing = temp_cloud_group_bearing_array[temp_cloud_individual_index] + temp_cloud_rotation;
							var temp_cloud_individual_distance = temp_cloud_group_distance_array[temp_cloud_individual_index];
							
							// Find Individual Cloud's UV from Cloud Group's Origin UV Position
							var temp_cloud_individual_uv_offset = haversine_distance_uv_offset(temp_cloud_u, temp_cloud_v, temp_cloud_individual_bearing, temp_cloud_individual_distance, temp_celestial_object_instance.radius);
							var temp_cloud_individual_u = temp_cloud_u + temp_cloud_individual_uv_offset[0];
							var temp_cloud_individual_v = temp_cloud_v + temp_cloud_individual_uv_offset[1];
							
							// Find Vertical Sphere Vector
							var temp_cloud_atan_value = (0.5 - temp_cloud_individual_u) * 2 * pi;
							var temp_cloud_asin_value = (0.5 - temp_cloud_individual_v) * pi;
							var temp_cloud_y_value = -sin(temp_cloud_asin_value);
							
							// Find Horizontal and Forwards Sphere Vectors
							var temp_cloud_sphere_horizontal_radius = sqrt(1.0 - temp_cloud_y_value * temp_cloud_y_value);
							var temp_cloud_x_value = temp_cloud_sphere_horizontal_radius * -sin(temp_cloud_atan_value);
							var temp_cloud_z_value = temp_cloud_sphere_horizontal_radius * -cos(temp_cloud_atan_value);
							
							// Find Individual Cloud's Position in World Space
							var temp_cloud_adjusted_height = temp_celestial_object_instance.radius + temp_cloud_individual_height;
							
							var temp_cloud_x = temp_cloud_adjusted_height * (temp_cloud_x_value * temp_celestial_obj_rotation_matrix[0] + temp_cloud_y_value * temp_celestial_obj_rotation_matrix[4] + temp_cloud_z_value * temp_celestial_obj_rotation_matrix[8]) + temp_celestial_object_instance.x;
							var temp_cloud_y = temp_cloud_adjusted_height * (temp_cloud_x_value * temp_celestial_obj_rotation_matrix[1] + temp_cloud_y_value * temp_celestial_obj_rotation_matrix[5] + temp_cloud_z_value * temp_celestial_obj_rotation_matrix[9]) + temp_celestial_object_instance.y;
							var temp_cloud_z = temp_cloud_adjusted_height * (temp_cloud_x_value * temp_celestial_obj_rotation_matrix[2] + temp_cloud_y_value * temp_celestial_obj_rotation_matrix[6] + temp_cloud_z_value * temp_celestial_obj_rotation_matrix[10]) + temp_celestial_object_instance.z;
							
							// Find Individual Cloud's Depth from Render Camera
							var temp_cloud_vx = temp_cloud_x - temp_render_start_x;
							var temp_cloud_vy = temp_cloud_y - temp_render_start_y;
							var temp_cloud_vz = temp_cloud_z - temp_render_start_z;
							
							var temp_cloud_depth = dot_product_3d(temp_cloud_vx, temp_cloud_vy, temp_cloud_vz, temp_dx, temp_dy, temp_dz) / temp_dm;
							
							// Index Cloud's Index and Depth into Planet's Cloud Depth Sorting Arrays
							array_push(clouds_render_depth_sorting_index_array, temp_cloud_count);
							array_push(clouds_render_depth_sorting_depth_array, temp_cloud_depth);
							
							// Index Cloud's Properties into Planet's Cloud Render Properties Lists
							ds_list_add(temp_celestial_object_instance.clouds_render_u_list, temp_cloud_individual_u);
							ds_list_add(temp_celestial_object_instance.clouds_render_v_list, temp_cloud_individual_v);
							ds_list_add(temp_celestial_object_instance.clouds_render_height_list, temp_cloud_individual_height);
							ds_list_add(temp_celestial_object_instance.clouds_render_radius_list, temp_cloud_individual_radius);
							ds_list_add(temp_celestial_object_instance.clouds_render_density_list, temp_cloud_density);
							ds_list_add(temp_celestial_object_instance.clouds_render_absorption_list, temp_cloud_absorption);
							
							// Increment Individual Cloud Index
							temp_cloud_individual_index++;
							
							// Increment Cloud Count
							temp_cloud_count++;
						}
					}
					
					// Increment Cloud Index
					temp_cloud_index++;
				}
				
				// Sort Celestial Simulator's Clouds Render Depth Sorting Array
				array_sort(clouds_render_depth_sorting_index_array, clouds_render_depth_sort);
				
				// Copy Depth Sorted Cloud Index Order to Planet's Cloud Index Array
				array_copy(temp_celestial_object_instance.clouds_index_array, 0, clouds_render_depth_sorting_index_array, 0, temp_cloud_count);
			}
			break;
		default:
			// Skip Celestial Object Depth Sorting Behaviour
			break;
	}
	
	// Index Celestial Object's Index into Celestial Simulator's Render Depth Sorting Arrays
	array_push(solar_system_render_depth_sorting_index_array, temp_celestial_object_index);
	
	// Increment Celestial Object Index
	temp_celestial_object_index++;
}

// Check if Celestial Simulator's Solar System Render Depth Sorting Array contains any entries
if (array_length(solar_system_render_depth_sorting_index_array) > 0)
{
	// Sort Celestial Simulator's Solar System Render Depth Sorting Array
	array_sort(solar_system_render_depth_sorting_index_array, solar_system_render_depth_sort);
}

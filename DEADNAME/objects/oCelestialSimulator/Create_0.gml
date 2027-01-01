/// @description Celestial Simulator Singleton Init Event
// Self-Creating Celestial Simulator Init Behaviour Event

// Global Celestial Simulator Properties
#macro CelestialSimulator global.celestial_simulator
#macro CelestialSimMaxLights 6
#macro CelestialSimMaxShadows 8
#macro CelestialSimMaxHydrosphereWaves 32

// Celestial Simulator Singleton Global Initialization
gml_pragma("global", @"room_instance_add(room_first, 0, 0, oCelestialSimulator);");

// Delete to prevent multiple Celestial Simulator Instances
if (instance_number(object_index) > 1) 
{
	instance_destroy(id, false);
	exit;
}

// Celestial Simulator Singleton
global.celestial_simulator = id;
sprite_index = -1;

#region Celestial Enums
// Celestial Simulator Enums
enum CelestialObjectType
{
	None,
	Sun,
	Planet
}

enum CelestialSubObjectType
{
	None,
	Unit,
	City,
	Satellite,
	Battle
}

enum CelestialSolarType
{
	Day = 0,
	Twilight = 1,
	Night = 2
}

enum CelestialSelectNodeType
{
	Any,
	Land,
	Sea
}
#endregion

#region Celestial Settings
// Celestial Simulator Settings
active = false;

// Camera Settings
camera_fov = 60;

camera_z_near = 1;
camera_z_far = 32000;

camera_z_near_depth_overpass = -(800 + camera_z_near);

camera_observing_instance_zoom_spd = 0.15;
camera_observing_instance_drag_spd_min = 0.2;
camera_observing_instance_drag_spd_max = 0.65;

camera_observing_instance_radius_offset_zoom_in_threshold = 0.1;

// Solar System Settings
background_star_sphere = geodesic_icosphere_create(2);

// Clock Settings
global_clock_delta_time_multiplier = 1;

global_clock_hydrosphere_delta_time_multiplier = 0.00082;

// Collision Settings
global_collision_check_interval = 8;

// Pathfinding Settings
global_pathfinding_queue_calculations_max = 5;

// Rendering Settings
global_noise_time_spd = 0.03;

global_hydrosphere_specular_intensity = 0.7;

global_clouds_scatter_point_samples_count = 8;
global_clouds_light_depth_samples_count = 8;
global_clouds_sample_scale = 0.008;
global_clouds_absorption = 0.25;
global_clouds_density = 1;
global_clouds_density_falloff = 5;
global_clouds_anisotropic_light_scattering_strength = 0.4;
global_clouds_alpha_blending_power = 1.5;
global_clouds_temporal_blue_noise_offset = 0.03;

global_atmosphere_scatter_point_samples_count = 25;
global_atmosphere_optical_depth_samples_count = 25;

global_no_atmosphere_radius_padding = 32;

global_sub_objects_unit_depth_offset = 5;
global_sub_objects_city_depth_offset = 10;
global_sub_objects_battle_depth_offset = -10;
global_sub_objects_default_depth_transparent_start = -0.4;
global_sub_objects_default_depth_transparent_end = -0.2;
global_sub_objects_satellite_depth_transparent_start = -0.3;
global_sub_objects_satellite_depth_transparent_end = 0.5;

global_render_path_depth_transparent_start = -0.4;
global_render_path_depth_transparent_end = -0.25;

// Bloom Settings
bloom_global_size = 3;
bloom_global_color = c_white;
bloom_global_intensity = 1.0;

// Sub Object UI Settings
sub_object_unit_vertical_offset = 2;
sub_object_city_name_vertical_offset = -8;

selected_unit_movement_path_color = c_white;

// Battle UI Settings
battle_platform_animation_spd = 0.01;
battle_platform_animation_square_size = 42;
battle_platform_animation_cycle_count = 2;

battle_platform_top_horizontal_width = 420;
battle_platform_top_vertical_position = 240;
battle_platform_bottom_horizontal_width = 620;
battle_platform_bottom_vertical_position = 340;

battle_tile_padding_horizontal = 0.0028;
battle_tile_padding_vertical = 0.01;

battle_camera_observing_lerp_spd = 0.05;
battle_camera_observing_lerp_multiplier = 1.8;

battle_unit_connection_color = make_color_rgb(240, 206, 82);

// Triangle UI Settings
triangle_angle = -105;
triangle_radius = 4;
triangle_offset = -5;

triangle_breath_padding = 5;

triangle_rotate_range = 30;
triangle_rotate_spd = 2;

triangle_animation_speed = 0.01;

#endregion

// Player Variables
player_faction = noone;

// Camera Variables
camera_instance = camera_create();

camera_position_x = 0;
camera_position_y = 0;
camera_position_z = 0;

camera_view_matrix = matrix_build_lookat(0, 0, 0, 0, 0, 1, 0, 1, 0);
camera_projection_matrix = matrix_build_projection_perspective_fov(-camera_fov, -640 / 360, camera_z_near, camera_z_far);

camera_observing_instance = noone;
camera_observing_instance_radius_offset_value = 0.5;

camera_observing_polar_horizontal_angle = 0;
camera_observing_polar_vertical_angle = 0;

camera_observing_drag = false;
camera_observing_drag_start_x = 0;
camera_observing_drag_start_y = 0;
camera_observing_drag_polar_horizontal_angle = 0;
camera_observing_drag_polar_vertical_angle = 0;

// Solar System Variables
solar_system_index = -1;
solar_systems = array_create(0);
solar_systems_ids = array_create(0);
solar_systems_names = array_create(0);
solar_systems_suns = array_create(0);
solar_systems_orbit_update_order = array_create(0);
solar_systems_background_stars_vertex_buffer = array_create(0);

// Clock Variables
global_clock_delta_time = 0;

// Pathfinding Variables
pathfinding_queue_list = ds_list_create();

// Faction Variables
factions = array_create(0);
faction_relationships = ds_map_create();

faction_available_id = 0;

// Activation & Deactivation Variables
deactivated = false;
activate_objects = array_create(0);

deactivated_solar_system_id = -1;
deactivated_camera_observing_instance = noone;

// Rendering Variables
global_noise_time = 0;
global_hydrosphere_time = 0;

solar_system_render_depth_sorting_index_array = array_create(0);
solar_system_render_depth_sorting_depth_array = array_create(0);

battle_depth_sorting_celestial_object_instance = noone;

clouds_render_depth_sorting_index_array = array_create(0);
clouds_render_depth_sorting_depth_array = array_create(0);

sub_objects_back_render_depth_sorting_index_array = array_create(0);
sub_objects_back_render_depth_sorting_depth_array = array_create(0);

sub_objects_front_render_depth_sorting_index_array = array_create(0);
sub_objects_front_render_depth_sorting_depth_array = array_create(0);

// Input Variables
input_select = false;
input_action = false;

// Selection Variables
sub_object_selected_instance = noone;

selected_unit_movement_path_ui = false;
selected_unit_movement_path_entries = 0;
selected_unit_movement_path_depth_sorting_index_array = array_create(0);
selected_unit_movement_path_depth_sorting_depth_array = array_create(0);
selected_unit_movement_path_point_a_position_x_array = array_create(0);
selected_unit_movement_path_point_a_position_y_array = array_create(0);
selected_unit_movement_path_point_a_alpha_array = array_create(0);
selected_unit_movement_path_point_b_position_x_array = array_create(0);
selected_unit_movement_path_point_b_position_y_array = array_create(0);
selected_unit_movement_path_point_b_alpha_array = array_create(0);

// Battle UI Variables
battle_platform_animation = false;
battle_platform_animation_momentum = 0;
battle_platform_animation_value = 0;
battle_platform_animation_cycles = 0;

battle_camera_observing_lerp = 0;
battle_camera_observing_polar_horizontal_angle = 0;
battle_camera_observing_polar_vertical_angle = 0;

battle_choreography_stack = array_create(0);

battle_combat_grid_calc = false;
battle_combat_grid_a_structs = array_create(CelestialBattleCombatGridColumns);
battle_combat_grid_b_structs = array_create(CelestialBattleCombatGridColumns);

var temp_combat_grid_column_index = 0;

repeat (CelestialBattleCombatGridColumns)
{
	// Initialize Combat Grid Column Arrays
	var temp_battle_combat_grid_column_a = array_create(CelestialBattleCombatGridRows);
	var temp_battle_combat_grid_column_b = array_create(CelestialBattleCombatGridRows);
	
	// Add Combat Grid Column Arrays to Combat Grid
	battle_combat_grid_a_structs[temp_combat_grid_column_index] = temp_battle_combat_grid_column_a;
	battle_combat_grid_b_structs[temp_combat_grid_column_index] = temp_battle_combat_grid_column_b;
	
	// Iterate through Combat Grid's Rows
	var temp_combat_grid_row_index = 0;
	
	repeat (CelestialBattleCombatGridRows)
	{
		// Initialize and Index the Combat Grid Tile Structs
		temp_battle_combat_grid_column_a[temp_combat_grid_row_index] =
		{
			// Tile Position
			tile_x: 0,
			tile_y: 0,
			
			// Tile Vertex Positions
			tile_ax: 0,
			tile_ay: 0,
			
			tile_bx: 0,
			tile_by: 0,
			
			tile_cx: 0,
			tile_cy: 0,
			
			tile_dx: 0,
			tile_dy: 0,
		};
		
		temp_battle_combat_grid_column_b[temp_combat_grid_row_index] = 
		{
			// Tile Position
			tile_x: 0,
			tile_y: 0,
			
			// Tile Vertex Positions
			tile_ax: 0,
			tile_ay: 0,
			
			tile_bx: 0,
			tile_by: 0,
			
			tile_cx: 0,
			tile_cy: 0,
			
			tile_dx: 0,
			tile_dy:0,
		};
		
		// Increment Combat Grid's Row Index
		temp_combat_grid_row_index++;
	}
	
	// Increment Combat Grid's Column Index
	temp_combat_grid_column_index++;
}

// Triangle UI Variables
triangle_animation_value = 0;
triangle_breath_value = 0;
triangle_draw_angle = 0;

tri_x_1 = 0;
tri_y_1 = 0;
tri_x_2 = 0;
tri_y_2 = 0;
tri_x_3 = 0;
tri_y_3 = 0;

// Celestial Ocean Caustics
ocean_caustics_texture = sprite_get_texture(sCelestial_Ocean_CausticsMap, 0);
ocean_caustics_animation_count = sprite_get_number(sCelestial_Ocean_CausticsMap);
ocean_caustics_animation_uvs = array_create(ocean_caustics_animation_count);

var temp_ocean_caustics_animation_index = 0;

repeat (ocean_caustics_animation_count)
{
	// Store Ocean Caustics Animation UVs
	ocean_caustics_animation_uvs[temp_ocean_caustics_animation_index] = sprite_get_uvs(sCelestial_Ocean_CausticsMap, temp_ocean_caustics_animation_index);
	
	// Delete Unused Ocean Caustics Animation UV Data
	array_resize(ocean_caustics_animation_uvs[temp_ocean_caustics_animation_index], 4);
	
	// Increment Ocean Caustics Animation Index
	temp_ocean_caustics_animation_index++;
}

// Surfaces
background_surface = -1;

temp_surface = -1;

celestial_body_render_surface = -1;
celestial_body_diffuse_surface = -1;
celestial_body_emissive_surface = -1;
celestial_body_atmosphere_depth_mask_surface = -1;

hydrosphere_atmosphere_depth_mask_surface = -1;

clouds_render_surface = -1;

post_processing_surface = -1;

diffuse_surface = -1;
emissive_surface = -1;
bloom_premult_surface = -1;

final_render_surface = -1;

clear_surfaces = function()
{
	// Clean Up Celestial Simulation Surfaces
	surface_free(CelestialSimulator.background_surface);
	CelestialSimulator.background_surface = -1;
	
	surface_free(CelestialSimulator.temp_surface);
	CelestialSimulator.temp_surface = -1;
	
	surface_free(CelestialSimulator.celestial_body_render_surface);
	CelestialSimulator.celestial_body_render_surface = -1;
	
	surface_free(CelestialSimulator.celestial_body_diffuse_surface);
	CelestialSimulator.celestial_body_diffuse_surface = -1;
	
	surface_free(CelestialSimulator.celestial_body_emissive_surface);
	CelestialSimulator.celestial_body_emissive_surface = -1;
	
	surface_free(CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
	CelestialSimulator.celestial_body_atmosphere_depth_mask_surface = -1;
	
	surface_free(CelestialSimulator.hydrosphere_atmosphere_depth_mask_surface);
	CelestialSimulator.hydrosphere_atmosphere_depth_mask_surface = -1;
	
	surface_free(CelestialSimulator.clouds_render_surface);
	CelestialSimulator.clouds_render_surface = -1;
	
	surface_free(CelestialSimulator.post_processing_surface);
	CelestialSimulator.post_processing_surface = -1;
	
	surface_free(CelestialSimulator.diffuse_surface);
	CelestialSimulator.diffuse_surface = -1;
	
	surface_free(CelestialSimulator.emissive_surface);
	CelestialSimulator.emissive_surface = -1;
	
	surface_free(CelestialSimulator.bloom_premult_surface);
	CelestialSimulator.bloom_premult_surface = -1;
	
	surface_free(CelestialSimulator.final_render_surface);
	CelestialSimulator.final_render_surface = -1;
}

// Textures
cloud_noise_texture = sprite_get_texture(sSystem_CloudNoise, 0);

// Vertex Formats
vertex_format_begin();
vertex_format_add_position_3d();
vertex_format_add_color();
vertex_format_add_texcoord();
icosphere_render_vertex_format = vertex_format_end();

vertex_format_begin();
vertex_format_add_position_3d();
vertex_format_add_color();
background_stars_render_vertex_format = vertex_format_end();

vertex_format_begin();
vertex_format_add_position();
square_uv_vertex_format = vertex_format_end();

vertex_format_begin();
vertex_format_add_position_3d();
square_uv_3x_wrap_vertex_format = vertex_format_end();

vertex_format_begin();
vertex_format_add_position_3d();
microclimate_triangle_uv_vertex_format = vertex_format_end();

// Vertex Buffers
square_uv_vertex_buffer = vertex_create_buffer();

vertex_begin(square_uv_vertex_buffer, square_uv_vertex_format);

vertex_position(square_uv_vertex_buffer, -1, -1);
vertex_position(square_uv_vertex_buffer, 1, -1);
vertex_position(square_uv_vertex_buffer, -1, 1);

vertex_position(square_uv_vertex_buffer, 1, 1);
vertex_position(square_uv_vertex_buffer, -1, 1);
vertex_position(square_uv_vertex_buffer, 1, -1);

vertex_end(square_uv_vertex_buffer);
vertex_freeze(square_uv_vertex_buffer);

square_uv_3x_wrap_vertex_buffer = vertex_create_buffer();

vertex_begin(square_uv_3x_wrap_vertex_buffer, square_uv_3x_wrap_vertex_format);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 0, -1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, -1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, -1);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 1, -1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, -1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, -1);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 0, 0);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, 0);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, 0);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 1, 0);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, 0);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, 0);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 0, 1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, 1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, 1);

vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 1, 1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 0, 1, 1);
vertex_position_3d(square_uv_3x_wrap_vertex_buffer, 1, 0, 1);

vertex_end(square_uv_3x_wrap_vertex_buffer);
vertex_freeze(square_uv_3x_wrap_vertex_buffer);

#region Celestial Shader Indexes
// Solar System Background Stars Unlit Rendering Shader Indexes
background_stars_unlit_shader_camera_position_index = shader_get_uniform(shd_background_stars_unlit, "in_CameraPosition");
background_stars_unlit_shader_camera_rotation_index = shader_get_uniform(shd_background_stars_unlit, "in_CameraRotation");
background_stars_unlit_shader_camera_dimensions_index = shader_get_uniform(shd_background_stars_unlit, "in_CameraDimensions");

// MRT (Unlit) Celestial Sprite Rendering Shader Indexes
celestial_sprite_unlit_shader_emissive_index = shader_get_uniform(shd_celestial_sprite_unlit, "u_Emissive");
celestial_sprite_unlit_shader_depth_index = shader_get_uniform(shd_celestial_sprite_unlit, "u_Depth");

// MRT (Unlit) Celestial Pathfinding Path Rendering Shader Indexes
celestial_path_unlit_shader_depth_index = shader_get_uniform(shd_celestial_path_unlit, "u_Depth");

// MRT Planet Microclimate Sprite Rendering Shader Indexes
planet_microclimate_sprite_render_shader_diffuse_index = shader_get_uniform(shd_planet_microclimate_sprite, "u_Diffuse");
planet_microclimate_sprite_render_shader_roughness_index = shader_get_uniform(shd_planet_microclimate_sprite, "u_Roughness");

// MRT Planet Decal Sprite Rendering Shader Indexes
planet_decal_sprite_render_shader_decal_position_index = shader_get_uniform(shd_planet_decal_sprite, "in_DecalPosition");

planet_decal_sprite_render_shader_sprite_uvs_index = shader_get_uniform(shd_planet_decal_sprite, "in_Sprite_UVs");
planet_decal_sprite_render_shader_sprite_horizontal_offset_index = shader_get_uniform(shd_planet_decal_sprite, "in_Sprite_HorizontalOffset");
planet_decal_sprite_render_shader_sprite_vertical_offset_index = shader_get_uniform(shd_planet_decal_sprite, "in_Sprite_VerticalOffset");

planet_decal_sprite_render_shader_surface_size_index = shader_get_uniform(shd_planet_decal_sprite, "in_SurfaceSize");

// MRT (Forward Rendered Lighting) Planet Lithosphere Lit Rendering Shader Indexes
planet_lithosphere_lit_shader_vsh_camera_position_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_vsh_CameraPosition");
planet_lithosphere_lit_shader_fsh_camera_position_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_fsh_CameraPosition");

planet_lithosphere_lit_shader_noise_time_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_NoiseTime");

planet_lithosphere_lit_shader_planet_radius_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_PlanetRadius");
planet_lithosphere_lit_shader_vsh_planet_elevation_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_vsh_PlanetElevation");
planet_lithosphere_lit_shader_fsh_planet_elevation_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_fsh_PlanetElevation");
planet_lithosphere_lit_shader_planet_position_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_PlanetPosition");
planet_lithosphere_lit_shader_planet_euler_angles_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_PlanetEulerAngles");

planet_lithosphere_lit_shader_planet_ocean_elevation_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_PlanetOceanElevation");
planet_lithosphere_lit_shader_planet_ocean_foam_size_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_PlanetOceanFoamSize");

planet_lithosphere_lit_shader_atmosphere_radius_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_AtmosphereRadius");

planet_lithosphere_lit_shader_light_exists_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Exists");

planet_lithosphere_lit_shader_light_position_x_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Position_X");
planet_lithosphere_lit_shader_light_position_y_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Position_Y");
planet_lithosphere_lit_shader_light_position_z_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Position_Z");

planet_lithosphere_lit_shader_light_color_r_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Color_R");
planet_lithosphere_lit_shader_light_color_g_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Color_G");
planet_lithosphere_lit_shader_light_color_b_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Color_B");

planet_lithosphere_lit_shader_light_radius_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Radius");
planet_lithosphere_lit_shader_light_falloff_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Falloff");
planet_lithosphere_lit_shader_light_intensity_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Intensity");
planet_lithosphere_lit_shader_light_emitter_size_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Light_Emitter_Size");

planet_lithosphere_lit_shader_shadow_exists_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Shadow_Exists");
planet_lithosphere_lit_shader_shadow_radius_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Shadow_Radius");

planet_lithosphere_lit_shader_shadow_position_x_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Shadow_Position_X");
planet_lithosphere_lit_shader_shadow_position_y_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Shadow_Position_Y");
planet_lithosphere_lit_shader_shadow_position_z_index = shader_get_uniform(shd_planet_lithosphere_lit, "in_Shadow_Position_Z");

planet_lithosphere_lit_shader_emissive_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_Emissive");

planet_lithosphere_lit_shader_ocean_caustics_texture_index = shader_get_sampler_index(shd_planet_lithosphere_lit, "in_OceanCausticsTexture");
planet_lithosphere_lit_shader_ocean_caustics_uvs_index = shader_get_uniform(shd_planet_lithosphere_lit, "u_OceanCausticUVs");

planet_lithosphere_lit_shader_planet_texture_index = shader_get_sampler_index(shd_planet_lithosphere_lit, "in_PlanetTexture");

// MRT (Forward Rendered Lighting) Planet Hydrosphere Lit Rendering Shader Indexes
planet_hydrosphere_lit_shader_vsh_camera_position_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_vsh_CameraPosition");
planet_hydrosphere_lit_shader_fsh_camera_position_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_fsh_CameraPosition");

planet_hydrosphere_lit_shader_vsh_time_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_vsh_Time");
planet_hydrosphere_lit_shader_fsh_time_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_fsh_Time");
planet_hydrosphere_lit_shader_noise_time_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_NoiseTime");

planet_hydrosphere_lit_shader_world_matrix_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WorldMatrix");

planet_hydrosphere_lit_shader_planet_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetRadius");
planet_hydrosphere_lit_shader_vsh_planet_elevation_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_vsh_PlanetElevation");
planet_hydrosphere_lit_shader_fsh_planet_elevation_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_fsh_PlanetElevation");
planet_hydrosphere_lit_shader_planet_position_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetPosition");
planet_hydrosphere_lit_shader_planet_euler_angles_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetEulerAngles");

planet_hydrosphere_lit_shader_planet_ocean_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetOceanRadius");
planet_hydrosphere_lit_shader_planet_ocean_elevation_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetOceanElevation");
planet_hydrosphere_lit_shader_planet_ocean_displacement_multiplier_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetOceanDisplacementMultiplier");

planet_hydrosphere_lit_shader_wave_count_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Waves");
planet_hydrosphere_lit_shader_wave_noise_length_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveNoiseLength");
planet_hydrosphere_lit_shader_wave_noise_intensity_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveNoiseIntensity");
planet_hydrosphere_lit_shader_wave_origin_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveOrigin");
planet_hydrosphere_lit_shader_wave_amplitude_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveAmplitude");
planet_hydrosphere_lit_shader_wave_frequency_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveFrequency");
planet_hydrosphere_lit_shader_wave_phase_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WavePhase");
planet_hydrosphere_lit_shader_wave_steepness_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_WaveSteepness");

planet_hydrosphere_lit_shader_pole_fade_e0_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PoleFade_e0");
planet_hydrosphere_lit_shader_pole_fade_e1_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PoleFade_e1");

planet_hydrosphere_lit_shader_fsh_planet_ocean_elevation_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_fsh_PlanetOceanElevation");
planet_hydrosphere_lit_shader_planet_ocean_roughness_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetOceanRoughness");
planet_hydrosphere_lit_shader_planet_ocean_color_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_PlanetOceanColor");

planet_hydrosphere_lit_shader_planet_ocean_rotation_speed_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Ocean_RotationSpeed");

planet_hydrosphere_lit_shader_ocean_foam_size_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Ocean_Foam_Size");

planet_hydrosphere_lit_shader_ocean_foam_color_a_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Ocean_Foam_ColorA");
planet_hydrosphere_lit_shader_ocean_foam_color_b_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Ocean_Foam_ColorB");

planet_hydrosphere_lit_shader_ocean_foam_map_index = shader_get_sampler_index(shd_planet_hydrosphere_lit, "in_Ocean_FoamMap");
planet_hydrosphere_lit_shader_ocean_foam_texture_index = shader_get_sampler_index(shd_planet_hydrosphere_lit, "in_Ocean_FoamTexture");
planet_hydrosphere_lit_shader_ocean_foam_edges_texture_index = shader_get_sampler_index(shd_planet_hydrosphere_lit, "in_Ocean_FoamEdgesTexture");

planet_hydrosphere_lit_shader_vsh_atmosphere_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_vsh_AtmosphereRadius");
planet_hydrosphere_lit_shader_fsh_atmosphere_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_fsh_AtmosphereRadius");

planet_hydrosphere_lit_shader_specular_intensity_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_SpecularIntensity");

planet_hydrosphere_lit_shader_light_exists_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Exists");

planet_hydrosphere_lit_shader_light_position_x_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Position_X");
planet_hydrosphere_lit_shader_light_position_y_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Position_Y");
planet_hydrosphere_lit_shader_light_position_z_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Position_Z");

planet_hydrosphere_lit_shader_light_color_r_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Color_R");
planet_hydrosphere_lit_shader_light_color_g_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Color_G");
planet_hydrosphere_lit_shader_light_color_b_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Color_B");

planet_hydrosphere_lit_shader_light_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Radius");
planet_hydrosphere_lit_shader_light_falloff_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Falloff");
planet_hydrosphere_lit_shader_light_intensity_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Intensity");
planet_hydrosphere_lit_shader_light_emitter_size_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Light_Emitter_Size");

planet_hydrosphere_lit_shader_shadow_exists_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Shadow_Exists");
planet_hydrosphere_lit_shader_shadow_radius_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Shadow_Radius");

planet_hydrosphere_lit_shader_shadow_position_x_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Shadow_Position_X");
planet_hydrosphere_lit_shader_shadow_position_y_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Shadow_Position_Y");
planet_hydrosphere_lit_shader_shadow_position_z_index = shader_get_uniform(shd_planet_hydrosphere_lit, "in_Shadow_Position_Z");

planet_hydrosphere_lit_shader_emissive_index = shader_get_uniform(shd_planet_hydrosphere_lit, "u_Emissive");

planet_hydrosphere_lit_shader_depth_surface_index = shader_get_sampler_index(shd_planet_hydrosphere_lit, "in_Depth_Surface");

// (Forward Rendered Lighting) Planet without Atmosphere Lit Rendering Shader Indexes
planet_no_atmosphere_lit_shader_planet_radius_index = shader_get_uniform(shd_planet_no_atmosphere_lit, "u_PlanetRadius");
planet_no_atmosphere_lit_shader_planet_position_index = shader_get_uniform(shd_planet_no_atmosphere_lit, "u_PlanetPosition");

planet_no_atmosphere_lit_shader_celestial_body_diffuse_surface_texture_index = shader_get_sampler_index(shd_planet_no_atmosphere_lit, "gm_CelestialBodyDiffuseSurface");
planet_no_atmosphere_lit_shader_celestial_body_emissive_surface_texture_index = shader_get_sampler_index(shd_planet_no_atmosphere_lit, "gm_CelestialBodyEmissiveSurface");

// (Forward Rendered Lighting) Planet Atmosphere Lit Rendering Shader Indexes
planet_atmosphere_lit_shader_camera_position_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_CameraPosition");
planet_atmosphere_lit_shader_camera_dimensions_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_CameraDimensions");

planet_atmosphere_lit_shader_noise_time_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_NoiseTime");

planet_atmosphere_lit_shader_scatter_point_samples_num_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_ScatterPointSamplesCount");
planet_atmosphere_lit_shader_optical_depth_samples_num_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_OpticalDepthSamplesCount");

planet_atmosphere_lit_shader_light_exists_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Exists");

planet_atmosphere_lit_shader_light_position_x_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Position_X");
planet_atmosphere_lit_shader_light_position_y_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Position_Y");
planet_atmosphere_lit_shader_light_position_z_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Position_Z");

planet_atmosphere_lit_shader_light_radius_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Radius");
planet_atmosphere_lit_shader_light_falloff_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Falloff");
planet_atmosphere_lit_shader_light_intensity_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Intensity");
planet_atmosphere_lit_shader_light_emitter_size_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Light_Emitter_Size");

planet_atmosphere_lit_shader_shadow_exists_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Shadow_Exists");
planet_atmosphere_lit_shader_shadow_radius_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Shadow_Radius");

planet_atmosphere_lit_shader_shadow_position_x_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Shadow_Position_X");
planet_atmosphere_lit_shader_shadow_position_y_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Shadow_Position_Y");
planet_atmosphere_lit_shader_shadow_position_z_index = shader_get_uniform(shd_planet_atmosphere_lit, "in_Shadow_Position_Z");

planet_atmosphere_lit_shader_vsh_atmosphere_radius_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_vsh_AtmosphereRadius");
planet_atmosphere_lit_shader_fsh_atmosphere_radius_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_fsh_AtmosphereRadius");
planet_atmosphere_lit_shader_atmosphere_density_falloff_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_AtmosphereDensityFalloff");
planet_atmosphere_lit_shader_atmosphere_scattering_coefficients_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_AtmosphereScatteringCoefficients");

planet_atmosphere_lit_shader_clouds_alpha_blending_power_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_CloudsAlphaBlendingPower");

planet_atmosphere_lit_shader_planet_radius_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_PlanetRadius");
planet_atmosphere_lit_shader_vsh_planet_position_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_vsh_PlanetPosition");
planet_atmosphere_lit_shader_fsh_planet_position_index = shader_get_uniform(shd_planet_atmosphere_lit, "u_fsh_PlanetPosition");

planet_atmosphere_lit_shader_clouds_surface_texture_index = shader_get_sampler_index(shd_planet_atmosphere_lit, "gm_AtmosphereCloudsSurface");
planet_atmosphere_lit_shader_planet_depth_mask_texture_index = shader_get_sampler_index(shd_planet_atmosphere_lit, "gm_AtmospherePlanetDepthMask");

planet_atmosphere_lit_shader_celestial_body_diffuse_surface_texture_index = shader_get_sampler_index(shd_planet_atmosphere_lit, "gm_CelestialBodyDiffuseSurface");
planet_atmosphere_lit_shader_celestial_body_emissive_surface_texture_index = shader_get_sampler_index(shd_planet_atmosphere_lit, "gm_CelestialBodyEmissiveSurface");

// MRT (Forward Rendered Lighting) Signed Distance Field Sphere-Shaped Volumetric Clouds Lit Rendering Shader Indexes
sdf_sphere_volumetric_clouds_lit_shader_camera_position = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_CameraPosition");

sdf_sphere_volumetric_clouds_lit_shader_noise_time_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_NoiseTime");

sdf_sphere_volumetric_clouds_lit_shader_cloud_noise_square_size_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudNoiseSquareSize");
sdf_sphere_volumetric_clouds_lit_shader_cloud_noise_cube_size_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudNoiseCubeSize");

sdf_sphere_volumetric_clouds_lit_shader_scatter_point_samples_count_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_ScatterPointSamplesCount");
sdf_sphere_volumetric_clouds_lit_shader_light_depth_samples_count_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_LightDepthSamplesCount");
sdf_sphere_volumetric_clouds_lit_shader_cloud_sample_scale_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudSampleScale");

sdf_sphere_volumetric_clouds_lit_shader_light_exists_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Exists");

sdf_sphere_volumetric_clouds_lit_shader_light_position_x_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Position_X");
sdf_sphere_volumetric_clouds_lit_shader_light_position_y_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Position_Y");
sdf_sphere_volumetric_clouds_lit_shader_light_position_z_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Position_Z");

sdf_sphere_volumetric_clouds_lit_shader_light_color_r_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Color_R");
sdf_sphere_volumetric_clouds_lit_shader_light_color_g_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Color_G");
sdf_sphere_volumetric_clouds_lit_shader_light_color_b_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Color_B");

sdf_sphere_volumetric_clouds_lit_shader_light_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Radius");
sdf_sphere_volumetric_clouds_lit_shader_light_falloff_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Falloff");
sdf_sphere_volumetric_clouds_lit_shader_light_intensity_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Intensity");
sdf_sphere_volumetric_clouds_lit_shader_light_emitter_size_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Light_Emitter_Size");

sdf_sphere_volumetric_clouds_lit_shader_shadow_exists_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Shadow_Exists");
sdf_sphere_volumetric_clouds_lit_shader_shadow_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Shadow_Radius");

sdf_sphere_volumetric_clouds_lit_shader_shadow_position_x_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Shadow_Position_X");
sdf_sphere_volumetric_clouds_lit_shader_shadow_position_y_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Shadow_Position_Y");
sdf_sphere_volumetric_clouds_lit_shader_shadow_position_z_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "in_Shadow_Position_Z");

sdf_sphere_volumetric_clouds_lit_shader_atmosphere_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_AtmosphereRadius");

sdf_sphere_volumetric_clouds_lit_shader_vsh_planet_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_vsh_PlanetRadius");
sdf_sphere_volumetric_clouds_lit_shader_fsh_planet_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_fsh_PlanetRadius");
sdf_sphere_volumetric_clouds_lit_shader_vsh_planet_position_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_vsh_PlanetPosition");
sdf_sphere_volumetric_clouds_lit_shader_fsh_planet_position_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_fsh_PlanetPosition");
sdf_sphere_volumetric_clouds_lit_shader_planet_euler_angles_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_PlanetEulerAngles");

sdf_sphere_volumetric_clouds_lit_shader_cloud_uv_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudUV");
sdf_sphere_volumetric_clouds_lit_shader_cloud_height_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudHeight");
sdf_sphere_volumetric_clouds_lit_shader_vsh_cloud_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_vsh_CloudRadius");
sdf_sphere_volumetric_clouds_lit_shader_fsh_cloud_radius_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_fsh_CloudRadius");

sdf_sphere_volumetric_clouds_lit_shader_cloud_absorption_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudAbsorption");
sdf_sphere_volumetric_clouds_lit_shader_cloud_density_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudDensity");
sdf_sphere_volumetric_clouds_lit_shader_cloud_density_falloff_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudDensityFalloff");
sdf_sphere_volumetric_clouds_lit_shader_cloud_anisotropic_light_scattering_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudAnisotropicLightScattering");

sdf_sphere_volumetric_clouds_lit_shader_cloud_color_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudColor");
sdf_sphere_volumetric_clouds_lit_shader_cloud_ambient_light_color_index = shader_get_uniform(shd_sdf_sphere_volumetric_cloud_lit, "u_CloudAmbientLightColor");

sdf_sphere_volumetric_clouds_lit_shader_planet_depth_mask_texture_index = shader_get_sampler_index(shd_sdf_sphere_volumetric_cloud_lit, "gm_AtmospherePlanetDepthMask");

// Celestial Hydrosphere Displacement Map Rendering Shader Indexes
celestial_hydrosphere_displacement_map_render_shader_texture_size_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_TextureSize");

celestial_hydrosphere_displacement_map_render_shader_time_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_Time");

celestial_hydrosphere_displacement_map_render_shader_hydrosphere_radius_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_HydrosphereRadius");

celestial_hydrosphere_displacement_map_render_shader_wave_count_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_Waves");
celestial_hydrosphere_displacement_map_render_shader_wave_noise_length_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveNoiseLength");
celestial_hydrosphere_displacement_map_render_shader_wave_noise_intensity_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveNoiseIntensity");
celestial_hydrosphere_displacement_map_render_shader_wave_origin_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveOrigin");
celestial_hydrosphere_displacement_map_render_shader_wave_amplitude_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveAmplitude");
celestial_hydrosphere_displacement_map_render_shader_wave_frequency_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveFrequency");
celestial_hydrosphere_displacement_map_render_shader_wave_phase_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WavePhase");
celestial_hydrosphere_displacement_map_render_shader_wave_steepness_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_WaveSteepness");

celestial_hydrosphere_displacement_map_render_shader_pole_fade_e0_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_PoleFade_e0");
celestial_hydrosphere_displacement_map_render_shader_pole_fade_e1_index = shader_get_uniform(shd_celestial_hydrosphere_displacement_render, "u_PoleFade_e1");

// Celestial Hydrosphere Jacobian Foam Map Rendering Shader Indexes
celestial_hydrosphere_jacobian_foam_shader_texture_size_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_TextureSize");

celestial_hydrosphere_jacobian_foam_shader_foam_a_min_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamA_Min");
celestial_hydrosphere_jacobian_foam_shader_foam_a_max_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamA_Max");
celestial_hydrosphere_jacobian_foam_shader_foam_a_sample_offset_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamA_SampleOffset");
celestial_hydrosphere_jacobian_foam_shader_foam_a_max_displacement_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamA_MaxDisplacement");

celestial_hydrosphere_jacobian_foam_shader_foam_b_min_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamB_Min");
celestial_hydrosphere_jacobian_foam_shader_foam_b_max_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamB_Max");
celestial_hydrosphere_jacobian_foam_shader_foam_b_sample_offset_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamB_SampleOffset");
celestial_hydrosphere_jacobian_foam_shader_foam_b_max_displacement_index = shader_get_uniform(shd_celestial_hydrosphere_jacobian_foam, "u_FoamB_MaxDisplacement");

// Celestial Hydrosphere Final Foam Map Rendering Shader Indexes
celestial_hydrosphere_final_foam_shader_texture_size_index = shader_get_uniform(shd_celestial_hydrosphere_final_foam, "u_TextureSize");

celestial_hydrosphere_final_foam_shader_delta_time_index = shader_get_uniform(shd_celestial_hydrosphere_final_foam, "u_DeltaTime");

celestial_hydrosphere_final_foam_shader_foam_decay_index = shader_get_uniform(shd_celestial_hydrosphere_final_foam, "u_FoamDecay");

celestial_hydrosphere_final_foam_shader_ocean_foam_history_index = shader_get_sampler_index(shd_celestial_hydrosphere_final_foam, "in_Ocean_Foam_History");
celestial_hydrosphere_final_foam_shader_ocean_foam_current_index = shader_get_sampler_index(shd_celestial_hydrosphere_final_foam, "in_Ocean_Foam_Current");

// Bloom Effect Surface Rendering Shader Indexes
bloom_effect_render_shader_surface_texel_size_index = shader_get_uniform(shd_celestial_bloom_effect_render, "in_TexelSize");
bloom_effect_render_shader_alpha_multiplier_index = shader_get_uniform(shd_celestial_bloom_effect_render, "in_AlphaMult");

bloom_effect_render_shader_diffusemap_index = shader_get_sampler_index(shd_celestial_bloom_effect_render, "in_DiffuseMap");
bloom_effect_render_shader_emissivemap_index = shader_get_sampler_index(shd_celestial_bloom_effect_render, "in_EmissiveMap");

// Sun Unlit Rendering Shader Indexes
sun_unlit_shader_radius_index = shader_get_uniform(shd_sun_unlit, "u_Radius");
sun_unlit_shader_elevation_index = shader_get_uniform(shd_sun_unlit, "u_Elevation");
sun_unlit_shader_position_index = shader_get_uniform(shd_sun_unlit, "u_Position");
sun_unlit_shader_euler_angles_index = shader_get_uniform(shd_sun_unlit, "u_EulerAngles");

// Celestial Combat Vertical Fade Rendering Shader Indexes
combat_vertical_fade_shader_fade_position_index = shader_get_uniform(shd_celestial_combat_vertical_fade, "in_FadePosition");
combat_vertical_fade_shader_fade_length_index = shader_get_uniform(shd_celestial_combat_vertical_fade, "in_FadeLength");
combat_vertical_fade_shader_fade_direction_index = shader_get_uniform(shd_celestial_combat_vertical_fade, "in_FadeDirection");

// Blur Horizontal (Wrapped) Shader Indexes
blur_horizontal_wrapped_shader_blur_width_index = shader_get_uniform(shd_blur_horizontal_wrap, "in_BlurWidth");
blur_horizontal_wrapped_shader_texel_width_index = shader_get_uniform(shd_blur_horizontal_wrap, "in_TexelWidth");

// Blur Vertical Shader Indexes
blur_vertical_shader_blur_height_index = shader_get_uniform(shd_blur_vertical, "in_BlurHeight");
blur_vertical_shader_texel_height_index = shader_get_uniform(shd_blur_vertical, "in_TexelHeight");
#endregion

// (Forward Rendered Lighting) Light Source Variables
light_source_exists = array_create(CelestialSimMaxLights);

light_source_position_x = array_create(CelestialSimMaxLights);
light_source_position_y = array_create(CelestialSimMaxLights);
light_source_position_z = array_create(CelestialSimMaxLights);

light_source_color_r = array_create(CelestialSimMaxLights);
light_source_color_g = array_create(CelestialSimMaxLights);
light_source_color_b = array_create(CelestialSimMaxLights);

light_source_radius = array_create(CelestialSimMaxLights);
light_source_falloff = array_create(CelestialSimMaxLights);
light_source_intensity = array_create(CelestialSimMaxLights);
light_source_emitter_size = array_create(CelestialSimMaxLights);

#region Depth Sort Functions
// Render Depth Sort Type Functions
sub_objects_back_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.sub_objects_back_render_depth_sorting_depth_array[next] < CelestialSimulator.sub_objects_back_render_depth_sorting_depth_array[current] ? -1 : 1;
}

sub_objects_front_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.sub_objects_front_render_depth_sorting_depth_array[next] < CelestialSimulator.sub_objects_front_render_depth_sorting_depth_array[current] ? -1 : 1;
}

clouds_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.clouds_render_depth_sorting_depth_array[next] < CelestialSimulator.clouds_render_depth_sorting_depth_array[current] ? -1 : 1;
}

selected_unit_movement_path_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.selected_unit_movement_path_depth_sorting_depth_array[next] < CelestialSimulator.selected_unit_movement_path_depth_sorting_depth_array[current] ? -1 : 1;
}

battle_unit_connection_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.battle_depth_sorting_celestial_object_instance.battle_unit_connection_depth_sorting_depth_array[next] < CelestialSimulator.battle_depth_sorting_celestial_object_instance.battle_unit_connection_depth_sorting_depth_array[current] ? -1 : 1;
}

solar_system_render_depth_sort = function(current, next) 
{
	return CelestialSimulator.solar_system_render_depth_sorting_depth_array[next] < CelestialSimulator.solar_system_render_depth_sorting_depth_array[current] ? -1 : 1;
}

battle_choreography_stack_depth_sort = function(current, next) 
{
	return next.vertical_depth > current.vertical_depth ? -1 : 1;
}
#endregion

#region Celestial Object Functions
// Sub Object Functions
select_sub_object_instance = function(sub_object_instance)
{
	// Set given Sub Object Instance as the Celestial Simulator's Selected Sub Object Instance
	sub_object_selected_instance = sub_object_instance;
	
	// Check if New Select Input Sub Object Instance Exists
	if (instance_exists(sub_object_selected_instance))
	{
		// Select Input Sub Object Behaviour
		switch (sub_object_selected_instance.celestial_sub_object_type)
		{
			case CelestialSubObjectType.Battle:
				// Reset Battle Selection Animation Variables
				battle_platform_animation = true;
				battle_platform_animation_momentum = 0;
				battle_platform_animation_value = 0;
				battle_platform_animation_cycles = 0;
				
				battle_camera_observing_lerp = 0;
				battle_camera_observing_polar_horizontal_angle = camera_observing_polar_horizontal_angle;
				battle_camera_observing_polar_vertical_angle = camera_observing_polar_vertical_angle;
				break;
			case CelestialSubObjectType.Unit:
			case CelestialSubObjectType.City:
			case CelestialSubObjectType.Satellite:
			default:
				break;
		}
	}
}
#endregion

#region Solar System Functions
// Solar System Functions
celestial_sim_activate = function()
{
	// Check if Celestial Simulator is already Deactivated
	if (!CelestialSimulator.deactivated)
	{
		return;
	}
	
	// Clear all unused Textures & Surfaces
	draw_texture_flush();
	
	// Iterate through Celestial Simulator's Activate Objects
	var temp_activate_objects_count = array_length(CelestialSimulator.activate_objects);
	var temp_activate_objects_index = temp_activate_objects_count - 1;
	
	repeat (temp_activate_objects_count)
	{
		// Find Activate Object Instance
		var temp_activate_object_instance = CelestialSimulator.activate_objects[temp_activate_objects_index];
		
		// Activate Object Instance Behaviour
		instance_activate_object(temp_activate_object_instance);
		
		// Decrement Activate Object Index
		temp_activate_objects_index--;
	}
	
	// Clear Celestial Simulator's Activate Objects Array
	if (temp_activate_objects_count > 0)
	{
		array_resize(CelestialSimulator.activate_objects, 0);
	}
	
	// Reset Celestial Simulator's Deactivated Status
	CelestialSimulator.deactivated = false;
	
	// Load Previous Solar System & Camera Observing Instance
	CelestialSimulator.load_solar_system(CelestialSimulator.deactivated_solar_system_id);
	CelestialSimulator.camera_observing_instance = instance_exists(CelestialSimulator.deactivated_camera_observing_instance) ? CelestialSimulator.deactivated_camera_observing_instance : noone;
}

celestial_sim_deactivate = function()
{
	// Check if Celestial Simulator is already Deactivated
	if (CelestialSimulator.deactivated)
	{
		return;
	}
	
	// Reset Celestial Simulator's Deactivated Solar System & Observing Variables
	CelestialSimulator.deactivated_solar_system_id = -1;
	CelestialSimulator.deactivated_camera_observing_instance = noone;
	
	// Check if Celestial Simulator's Current Solar System is an Empty Index
	if (CelestialSimulator.solar_system_index != -1)
	{
		// Update Celestial Simulator's Deactivated Solar System & Observing Variables as the last active Solar System
		CelestialSimulator.deactivated_solar_system_id = CelestialSimulator.solar_systems_ids[CelestialSimulator.solar_system_index];
		CelestialSimulator.deactivated_camera_observing_instance = CelestialSimulator.camera_observing_instance;
	}
	
	// Load Empty Solar System
	CelestialSimulator.load_solar_system(-1);
	
	// Perform Celestial Simulator's Clear Surfaces Behaviour
	CelestialSimulator.clear_surfaces();
	
	// Clear Celestial Simulator's Activate Objects Array
	array_resize(CelestialSimulator.activate_objects, 0);
	
	// Iterate through Solar Systems
	var temp_solar_system_count = array_length(CelestialSimulator.solar_systems_ids);
	var temp_solar_system_index = temp_solar_system_count - 1;
	
	repeat (temp_solar_system_count)
	{
		// Find Solar System Array
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		// Iterate through Solar System's Array of Celestial Objects
		for (var l = array_length(temp_solar_system) - 1; l >= 0; l--)
		{
			// Find Celestial Object Instance
			var temp_celestial_object = temp_solar_system[l];
			
			// Iterate through Celestial Object's Battle Instances
			var temp_battle_count = array_length(temp_celestial_object.battles);
			var temp_battle_index = temp_battle_count - 1;
			
			repeat (temp_battle_count)
			{
				// Find Battle Instance
				var temp_battle_instance = temp_celestial_object.battles[temp_battle_index];
				
				// Iterate through Battle Instance's Combat Units
				var temp_battle_combat_units_count = array_length(temp_battle_instance.battle_combat_units);
				var temp_battle_combat_units_index = temp_battle_combat_units_count - 1;
				
				repeat (temp_battle_combat_units_count)
				{
					// Find Battle Combat Unit's Instance
					var temp_battle_combat_unit_instance = temp_battle_instance.battle_combat_units[temp_battle_combat_units_index];
					
					// Check if Battle's Combat Unit Instance belongs to a Celestial Unit Instance
					if (!instance_exists(temp_battle_combat_unit_instance.unit_instance))
					{
						// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
						array_push(CelestialSimulator.activate_objects, temp_battle_combat_unit_instance);
						instance_deactivate_object(temp_battle_combat_unit_instance);
					}
					
					// Decrement Battle Combat Unit Index
					temp_battle_combat_units_index--;
				}
				
				// Iterate through Battle Instance's Combat Actions
				var temp_battle_combat_actions_count = array_length(temp_battle_instance.battle_combat_actions);
				var temp_battle_combat_actions_index = temp_battle_combat_actions_count - 1;
				
				repeat (temp_battle_combat_actions_count)
				{
					// Find Battle Combat Action's Instance
					var temp_battle_combat_action_instance = temp_battle_instance.battle_combat_actions[temp_battle_combat_actions_index];
					
					// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
					array_push(CelestialSimulator.activate_objects, temp_battle_combat_action_instance);
					instance_deactivate_object(temp_battle_combat_action_instance);
					
					// Decrement Battle Combat Action Index
					temp_battle_combat_actions_index--;
				}
				
				// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
				array_push(CelestialSimulator.activate_objects, temp_battle_instance);
				instance_deactivate_object(temp_battle_instance);
				
				// Decrement Battle Index
				temp_battle_index--;
			}
			
			// Iterate through Celestial Object's Unit Instances
			var temp_unit_count = array_length(temp_celestial_object.units);
			var temp_unit_index = temp_unit_count - 1;
			
			repeat (temp_unit_count)
			{
				// Find Unit's Instance
				var temp_unit_instance = temp_celestial_object.units[temp_unit_index];
				
				// Iterate through Unit Instance's Combat Units
				var temp_combat_units_count = array_length(temp_unit_instance.combat_units);
				var temp_combat_units_index = temp_combat_units_count - 1;
				
				repeat (temp_combat_units_count)
				{
					// Find Combat Unit's Instance
					var temp_combat_unit_instance = temp_unit_instance.combat_units[temp_combat_units_index];
					
					// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
					array_push(CelestialSimulator.activate_objects, temp_combat_unit_instance);
					instance_deactivate_object(temp_combat_unit_instance);
					
					// Decrement Combat Unit Index
					temp_combat_units_index--;
				}
				
				// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
				array_push(CelestialSimulator.activate_objects, temp_unit_instance);
				instance_deactivate_object(temp_unit_instance);
				
				// Decrement Unit Index
				temp_unit_index--;
			}
			
			// Iterate through Celestial Object's City Instances
			var temp_city_count = array_length(temp_celestial_object.cities);
			var temp_city_index = temp_city_count - 1;
			
			repeat (temp_city_count)
			{
				// Find City Instance
				var temp_city_instance = temp_celestial_object.cities[temp_city_index];
				
				// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
				array_push(CelestialSimulator.activate_objects, temp_city_instance);
				instance_deactivate_object(temp_city_instance);
				
				// Decrement City Index
				temp_city_index--;
			}
			
			// Iterate through Celestial Object's Satellite Instances
			var temp_satellite_count = array_length(temp_celestial_object.satellites);
			var temp_satellite_index = temp_satellite_count - 1;
			
			repeat (temp_satellite_count)
			{
				// Find Satellite's Instance
				var temp_satellite_instance = temp_celestial_object.satellites[temp_satellite_index];
				
				// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
				array_push(CelestialSimulator.activate_objects, temp_satellite_instance);
				instance_deactivate_object(temp_satellite_instance);
				
				// Decrement Satellite Index
				temp_satellite_index--;
			}
			
			// Index Object within Celestial Simulator's Activate Objects Array and Deactivate Object
			array_push(CelestialSimulator.activate_objects, temp_celestial_object);
			instance_deactivate_object(temp_celestial_object);
		}
		
		// Decrement Solar System Index
		temp_solar_system_index--;
	}
	
	// Set Celestial Simulator Inactive
	CelestialSimulator.active = false;
	
	// Pause Celestial Simulator by setting Celestial Simulator's Clock Speed Multiplier to Zero
	CelestialSimulator.global_clock_delta_time_multiplier = 0;
	
	// Set Celestial Simulator's Deactivated Status
	CelestialSimulator.deactivated = true;
	
	// Clear all unused Textures & Surfaces
	draw_texture_flush();
}

clear_celestial_sim = function()
{
	// Iterate through Solar Systems
	var temp_solar_system_count = array_length(CelestialSimulator.solar_systems_ids);
	var temp_solar_system_index = temp_solar_system_count - 1;
	
	repeat (temp_solar_system_count)
	{
		// Delete Solar System
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		for (var l = array_length(temp_solar_system) - 1; l >= 0; l--)
		{
			// Find Celestial Object Instance
			var temp_celestial_object = temp_solar_system[l];
			
			// Destroy Celestial Object Instance
			instance_destroy(temp_celestial_object);
			
			// Reset Solar System Array Index
			temp_solar_system[l] = noone;
		}
		
		array_resize(temp_solar_system, 0);
		array_delete(CelestialSimulator.solar_systems, temp_solar_system_index, 1);
		
		// Delete Solar System's Update Order Array from Celestial Simulator's Arrays
		var temp_solar_system_update_order = CelestialSimulator.solar_systems_orbit_update_order[temp_solar_system_index];
		array_resize(temp_solar_system_update_order, 0);
		array_delete(CelestialSimulator.solar_systems_orbit_update_order, temp_solar_system_index, 1);
		
		// Delete Background Stars Vertex Buffer from Background Stars Vertex Buffer Array
		vertex_delete_buffer(CelestialSimulator.solar_systems_background_stars_vertex_buffer[temp_solar_system_index]);
		CelestialSimulator.solar_systems_background_stars_vertex_buffer[temp_solar_system_index] = -1;
		
		// Decrement Solar System Index
		temp_solar_system_index--;
	}
	
	// Clear all Celestial Simulator's Solar System Arrays
	array_resize(CelestialSimulator.solar_systems, 0);
	array_resize(CelestialSimulator.solar_systems_ids, 0);
	array_resize(CelestialSimulator.solar_systems_names, 0);
	array_resize(CelestialSimulator.solar_systems_suns, 0);
	array_resize(CelestialSimulator.solar_systems_orbit_update_order, 0);
	array_resize(CelestialSimulator.solar_systems_background_stars_vertex_buffer, 0);
	
	// Clear Celestial Simulator's Factions
	array_resize(CelestialSimulator.factions, 0);
	ds_map_clear(CelestialSimulator.faction_relationships);
	CelestialSimulator.faction_available_id = 0;
	
	// Destroy Remaining Celestial Instances
	with (oCelestialFaction)
	{
		instance_destroy();
	}
	
	with (oCelestialBody)
	{
		instance_destroy();
	}
	
	with (oCelestialSubObject)
	{
		instance_destroy();
	}
	
	with (oCelestialBattle)
	{
		instance_destroy();
	}
}

add_solar_system = function(solar_system_id, solar_system_name)
{
	// Check if Solar System ID already exists
	if (array_contains(CelestialSimulator.solar_systems_ids, solar_system_id))
	{
		// Solar System already exists - Early Return
		return;
	}
	
	// Create Solar System and Index Solar System in Celestial Simulator's Solar System Arrays
	var temp_solar_system_index = array_length(CelestialSimulator.solar_systems);
	
	array_push(CelestialSimulator.solar_systems, array_create(0));
	array_push(CelestialSimulator.solar_systems_ids, solar_system_id);
	array_push(CelestialSimulator.solar_systems_names, solar_system_name);
	array_push(CelestialSimulator.solar_systems_suns, noone);
	array_push(CelestialSimulator.solar_systems_orbit_update_order, array_create(0));
	array_push(CelestialSimulator.solar_systems_background_stars_vertex_buffer, -1);
}

remove_solar_system = function(solar_system_id)
{
	// Find Solar System's Index based on Solar System ID
	var temp_solar_system_index = array_get_index(CelestialSimulator.solar_systems_ids, solar_system_id);
	
	// Check if Solar System ID exists in Celestial Simulator's Solar Systems 
	if (temp_solar_system_index != -1)
	{
		// Solar System exists - Delete Solar System
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		for (var l = array_length(temp_solar_system) - 1; l >= 0; l--)
		{
			// Find Celestial Object Instance
			var temp_celestial_object = temp_solar_system[l];
			
			// Destroy Celestial Object Instance
			instance_destroy(temp_celestial_object);
			
			// Reset Solar System Array Index
			temp_solar_system[l] = noone;
		}
		
		array_resize(temp_solar_system, 0);
		array_delete(CelestialSimulator.solar_systems, temp_solar_system_index, 1);
		
		// Delete Solar System's ID, Name, and Sun Instance from Celestial Simulator's Arrays
		array_delete(CelestialSimulator.solar_systems_ids, temp_solar_system_index, 1);
		array_delete(CelestialSimulator.solar_systems_names, temp_solar_system_index, 1);
		array_delete(CelestialSimulator.solar_systems_suns, temp_solar_system_index, 1);
		
		// Delete Solar System's Update Order Array from Celestial Simulator's Arrays
		var temp_solar_system_update_order = CelestialSimulator.solar_systems_orbit_update_order[temp_solar_system_index];
		array_resize(temp_solar_system_update_order, 0);
		array_delete(CelestialSimulator.solar_systems_orbit_update_order, temp_solar_system_index, 1);
		
		// Delete Background Stars Vertex Buffer from Background Stars Vertex Buffer Array
		vertex_delete_buffer(CelestialSimulator.solar_systems_background_stars_vertex_buffer[temp_solar_system_index]);
		CelestialSimulator.solar_systems_background_stars_vertex_buffer[temp_solar_system_index] = -1;
		array_delete(CelestialSimulator.solar_systems_background_stars_vertex_buffer, temp_solar_system_index, 1);
	}
	
	// Check if Celestial Simulator's Current Solar System is the Solar System that was just deleted
	if (CelestialSimulator.solar_system_index == solar_system_id)
	{
		// Load Empty Solar System
		CelestialSimulator.solar_system_index = -1;
	}
}

add_celestial_object = function(solar_system_id, celestial_object)
{
	// Find Solar System's Index based on Solar System ID
	var temp_solar_system_index = array_get_index(CelestialSimulator.solar_systems_ids, solar_system_id);
	
	// Check if Solar System ID exists
	if (temp_solar_system_index != -1)
	{
		// Find Solar System Array
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		// Index Celestial Object in Solar System Array
		var temp_solar_system_celestial_object_index = array_length(temp_solar_system);
		temp_solar_system[temp_solar_system_celestial_object_index] = celestial_object;
		
		// Set Celestial Object's Solar System ID
		celestial_object.solar_system_id = CelestialSimulator.solar_systems_ids[temp_solar_system_index];
		
		// Find Solar System Update Order Array
		var temp_solar_system_update_order = CelestialSimulator.solar_systems_orbit_update_order[temp_solar_system_index];
		
		// Index Celestial Object into Solar System's Update Order Array
		array_push(temp_solar_system_update_order, temp_solar_system_celestial_object_index);
		
		// Update the Orbit Parent Instance of every Celestial Object in the Solar System connected to the added Celestial Object
		for (var n = 0; n < array_length(temp_solar_system); n++)
		{
			if (temp_solar_system[n].celestial_id == celestial_object.orbit_id)
			{
				celestial_object.orbit_parent_instance = temp_solar_system[n];
			}
			else if (temp_solar_system[n].orbit_id == celestial_object.celestial_id)
			{
				temp_solar_system[n].orbit_parent_instance = celestial_object;
			}
		}
		
		// Update Solar System Sun Instance if Sun
		if (celestial_object.celestial_object_type == CelestialObjectType.Sun and !instance_exists(CelestialSimulator.solar_systems_suns[temp_solar_system_index]))
		{
			CelestialSimulator.solar_systems_suns[temp_solar_system_index] = celestial_object;
		}
	}
}

remove_celestial_object = function(solar_system_id, celestial_object)
{
	// Find Solar System's Index based on Solar System ID
	var temp_solar_system_index = array_get_index(CelestialSimulator.solar_systems_ids, solar_system_id);
	
	// Check if Solar System ID exists
	if (temp_solar_system_index != -1)
	{
		// Find Solar System Array
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		// Index Celestial Object in Solar System Array
		var temp_solar_system_celestial_object_index = array_get_index(temp_solar_system, celestial_object);
		
		// Check if Celestial Object existed in Solar System
		if (temp_solar_system_celestial_object_index != -1)
		{
			// Find Solar System Update Order Array
			var temp_solar_system_update_order = CelestialSimulator.solar_systems_orbit_update_order[temp_solar_system_index];
			
			// Remove Celestial Object from the Solar System and Solar System Orbit Update Order
			array_delete(temp_solar_system, temp_solar_system_celestial_object_index, 1);
			array_delete(temp_solar_system_update_order, temp_solar_system_celestial_object_index, 1);
			
			// Update the Orbit Parent Instance of every Celestial Object in the Solar System connected to the added Celestial Object
			for (var n = 0; n < array_length(temp_solar_system); n++)
			{
				if (temp_solar_system[n].orbit_id == celestial_object.celestial_id)
				{
					temp_solar_system[n].orbit_parent_instance = noone;
				}
			}
			
			// Remove Celestial Object as Solar System Sun Instance if it was the active Sun in the Solar System
			if (CelestialSimulator.solar_systems_suns[temp_solar_system_index] == celestial_object)
			{
				CelestialSimulator.solar_systems_suns[temp_solar_system_index] = noone;
			}
		}
	}
}

load_solar_system = function(solar_system_id)
{
	// Check if Celestial Simulator has a Solar System already Loaded
	if (CelestialSimulator.solar_system_index != -1)
	{
		// Iterate through Unloaded Solar System's Celestial Objects
		var temp_unloaded_solar_system = CelestialSimulator.solar_systems[CelestialSimulator.solar_system_index];
		
		for (var l = array_length(temp_unloaded_solar_system) - 1; l >= 0; l--)
		{
			// Find Celestial Object Instance within Solar System being Unloaded
			var temp_unloaded_celestial_object = temp_unloaded_solar_system[l];
			
			// Perform Celestial Object's Solar System Unloading Behaviour based on Celestial Object Type
			switch (temp_unloaded_celestial_object.celestial_object_type)
			{
				case CelestialObjectType.Planet:
				case CelestialObjectType.Sun:
					// Clear all Surfaces belonging to the Celestial Object
					temp_unloaded_celestial_object.clear_surfaces();
					break;
				case CelestialObjectType.None:
				default:
					// Empty Celestial Object Type - Skip Behaviour
					break;
			}
		}
	}
	
	// Check if Solar System is an Empty Index
	if (solar_system_id == -1 or !array_contains(CelestialSimulator.solar_systems_ids, solar_system_id))
	{
		// Load Empty Solar System
		CelestialSimulator.solar_system_index = -1;
		return;
	}
	
	// Solar System with Solar System ID exists - Load Solar System
	CelestialSimulator.solar_system_index = array_get_index(CelestialSimulator.solar_systems_ids, solar_system_id);
	
	// Reset Celestial Simulator Selected Celestial Combat Object
	CelestialSimulator.select_sub_object_instance(noone);
	
	// Reset Celestial Simulator Camera Observing Instance
	CelestialSimulator.camera_observing_instance = noone;
	
	// Reset Celestial Unit Notifications
	with (oCelestialUnit)
	{
		// Reset Unit Notification Timers
		emotion_battle_popup_timer = -1;
	}
	
	// Reset Celestial City Notifications
	with (oCelestialCity)
	{
		// Destroy City Notifications Array
		var temp_notification_count = array_length(notifications);
		var temp_notification_index = temp_notification_count - 1;
		
		repeat (temp_notification_count)
		{
			// Delete Notifications Struct
			delete notifications[temp_notification_index];
			
			// Decrement Notifications Index
			temp_notification_index--;
		}
		
		array_resize(notifications, 0);
	}
}

create_celestial_shadows = function(solar_system_id, celestial_ids_array)
{
	// Find Solar System's Index based on Solar System ID
	var temp_solar_system_index = array_get_index(CelestialSimulator.solar_systems_ids, solar_system_id);
	
	// Check if Solar System ID exists
	if (temp_solar_system_index != -1)
	{
		// Find Solar System Array
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		// Create Empty Celestial Objects Array
		var temp_celestial_objects_array = array_create(0);
		
		// Iterate through Celestial Objects within Solar System to check if they 
		for (var n = 0; n < array_length(temp_solar_system); n++)
		{
			// Check if Celestial Object's Celestial ID matches any Celestial ID in the given Celestial IDs Array
			if (!array_contains(celestial_ids_array, temp_solar_system[n].celestial_id))
			{
				continue;
			}
			
			// Celestial Object Type Behaviour
			switch (temp_solar_system[n].celestial_object_type)
			{
				case CelestialObjectType.Planet:
					// Celestial Object Type does support Shadows - Add Celestial Object for Shadow Indexing
					array_push(temp_celestial_objects_array, temp_solar_system[n]);
					break;
				default:
					// Celestial Object Type does not support Shadows - Skip Behaviour
					break;
			}
		}
		
		// Iterate through Celestial Object Array to add Shadows to each other
		for (var j = array_length(temp_celestial_objects_array) - 1; j >= 0; j--)
		{
			// Nested Loop to add each others' Shadows
			for (var l = array_length(temp_celestial_objects_array) - 1; l >= 0; l--)
			{
				// Check if on the same index - Can't add your own shadow
				if (j == l)
				{
					continue;
				}
				
				// Check if this Celestial Object already has the Celestial Object about to be added as a Shadow
				if (array_contains(temp_celestial_objects_array[j].sphere_shadow_instance, temp_celestial_objects_array[l].sphere_shadow_instance))
				{
					continue;
				}
				
				// Iterate through Celestial Object's Shadow Array to add Shadow
				for (var m = 0; m < CelestialSimMaxShadows; m++)
				{
					if (!instance_exists(temp_celestial_objects_array[j].sphere_shadow_instance[m]) or !temp_celestial_objects_array[j].sphere_shadow_exists[m])
					{
						// Add Shadow Instance
						temp_celestial_objects_array[j].sphere_shadow_exists[m] = true;
						temp_celestial_objects_array[j].sphere_shadow_instance[m] = temp_celestial_objects_array[l];
						
						// Exit Loop
						break;
					}
				}
			}
		}
	}
}

reset_solar_system_orbit_update_order = function(solar_system_id)
{
	// Establish empty Solar System Index
	var temp_solar_system_index = -1;
	
	// Iterate through Solar System IDs to check if Solar System exists
	for (var q = 0; q < array_length(CelestialSimulator.solar_systems_ids); q++)
	{
		// Solar System ID comparison
		if (solar_system_id == CelestialSimulator.solar_systems_ids[q])
		{
			// Solar System exists - Reset Solar System's Update Order
			temp_solar_system_index = q;
			break;
		}
	}
	
	// Check if Solar System ID exists
	if (temp_solar_system_index != -1)
	{
		// Find Solar System Array
		var temp_solar_system = CelestialSimulator.solar_systems[temp_solar_system_index];
		
		// Find Solar System Orbit Update Order Array
		var temp_solar_system_update_order = CelestialSimulator.solar_systems_orbit_update_order[temp_solar_system_index];
		
		// Clear Solar System Orbit Update Order Array
		array_resize(temp_solar_system_update_order, 0);
		
		// Create Orbit Update Order Sorting DS Lists
		var temp_solar_system_index_list = ds_list_create();
		var temp_solar_system_orbit_id_list = ds_list_create();
		var temp_solar_system_celestial_id_list = ds_list_create();
		
		// Iterate through Solar System Celestial Objects to index Orbit Parents
		for (var l = array_length(temp_solar_system) - 1; l >= 0; l--)
		{
			// Check if Orbit ID is valid
			if (string_length(temp_solar_system[l].orbit_id) == 0)
			{
				// Celestial Object does not have an Orbit Parent - Add Celestial Object Index to Execution Order
				array_push(temp_solar_system_update_order, l);
			}
			else
			{
				// Index Celestial Object in Orbit Update Order Sorting Lists
				ds_list_add(temp_solar_system_index_list, l);
				ds_list_add(temp_solar_system_orbit_id_list, temp_solar_system[l].orbit_id);
				ds_list_add(temp_solar_system_celestial_id_list, temp_solar_system[l].celestial_id);
			}
		}
		
		// Add all remaining unsorted Celestial Objects in Solar System to Orbit Update Order Array
		while (ds_list_size(temp_solar_system_index_list) > 0)
		{
			// Iterate through all Celestial Objects 
			for (var n = ds_list_size(temp_solar_system_index_list) - 1; n >= 0; n--)
			{
				// Check if Celestial Object has an Orbit Parent still waiting to be Indexed
				if (ds_list_find_index(temp_solar_system_celestial_id_list, ds_list_find_value(temp_solar_system_orbit_id_list, n)) == -1)
				{
					// Index Celestial Object in Solar System's Orbit Update Order Array
					array_push(temp_solar_system_update_order, ds_list_find_value(temp_solar_system_index_list, n));
					
					// Remove Celestial Object from Orbit Update Order Sorting Lists
					ds_list_delete(temp_solar_system_index_list, n);
					ds_list_delete(temp_solar_system_orbit_id_list, n);
					ds_list_delete(temp_solar_system_celestial_id_list, n);
				}
			}
		}
		
		// Destroy Unused Solar System Orbit Update Order Sorting DS Lists
		ds_list_destroy(temp_solar_system_index_list);
		ds_list_destroy(temp_solar_system_orbit_id_list);
		ds_list_destroy(temp_solar_system_celestial_id_list);
		
		temp_solar_system_index_list = -1;
		temp_solar_system_orbit_id_list = -1;
		temp_solar_system_celestial_id_list = -1;
	}
}

generate_solar_system_background_stars_vertex_buffer = function(solar_system_id, stars)
{
	// Establish empty Solar System Index
	var temp_solar_system_index = -1;
	
	// Iterate through Solar System IDs to check if Solar System exists
	for (var q = 0; q < array_length(CelestialSimulator.solar_systems_ids); q++)
	{
		// Solar System ID comparison
		if (solar_system_id == CelestialSimulator.solar_systems_ids[q])
		{
			// Solar System exists - Create Solar System Background Stars Vertex Buffer
			temp_solar_system_index = q;
			break;
		}
	}
	
	// Check if Solar System ID exists
	if (temp_solar_system_index == -1)
	{
		// Solar System does not exist - Early Return
		return;
	}
	
	// Begin Initialization of Background Stars Vertex Buffer
	var temp_background_stars_vertex_buffer = vertex_create_buffer();
	vertex_begin(temp_background_stars_vertex_buffer, CelestialSimulator.background_stars_render_vertex_format);
	
	// Star Color Classes
	var temp_star_class_m_color = make_color_rgb(230, 129, 118);	// Light Red
	var temp_star_class_k_color = make_color_rgb(242, 185, 151);	// Light Orange
	var temp_star_class_g_color = make_color_rgb(242, 212, 109);	// Light Yellow
	var temp_star_class_f_color = make_color_rgb(247, 238, 204);	// White-ish Pale Yellow
	var temp_star_class_a_color = make_color_rgb(211, 247, 250);	// White-ish Blue
	var temp_star_class_b_color = make_color_rgb(151, 214, 255);	// Light Blue
	var temp_star_class_o_color = make_color_rgb(55, 145, 255);		// Very Blue
	
	// Iterate through creation of the given number of Background Stars
	repeat (stars)
	{
		// Generate Star Radius
		var temp_star_radius = 0.35;
		
		// Generate Star Color
		var temp_star_alpha = random_range(0.95, 1);
		var temp_star_color = c_white;
		var temp_star_color_value = random(1);
		
		if (temp_star_color_value < 0.2)
		{
			temp_star_color = merge_color(c_white, temp_star_class_m_color, sqr(random(1.0)));
			temp_star_radius *= random_range(2, 3);
		}
		else if (temp_star_color_value < 0.4)
		{
			temp_star_color = merge_color(c_white, temp_star_class_k_color, sqr(random(1.0)));
			temp_star_radius *= random_range(2, 3);
		}
		else if (temp_star_color_value < 0.6)
		{
			temp_star_color = merge_color(c_white, temp_star_class_g_color, sqr(random(1.0)));
			temp_star_radius *= random_range(3, 5);
		}
		else if (temp_star_color_value < 0.9)
		{
			temp_star_color = merge_color(c_white, temp_star_class_f_color, sqr(random(1.0)));
			temp_star_radius *= random_range(3, 5);
		}
		else if (temp_star_color_value < 0.95)
		{
			temp_star_color = merge_color(c_white, temp_star_class_a_color, sqr(random(1.0)));
			temp_star_radius *= random_range(3, 5);
		}
		else if (temp_star_color_value < 0.99)
		{
			temp_star_color = merge_color(c_white, temp_star_class_b_color, sqr(random(1.0)));
			temp_star_radius *= random_range(3, 6);
		}
		else
		{
			temp_star_color = merge_color(c_white, temp_star_class_o_color, sqr(random(1.0)));
			temp_star_radius *= random_range(3, 6);
		}
		
		// Generate Star Position
		var temp_star_position_radius = random_range(580, 720);
		var temp_star_position_vector = random_sphere_vector();
		
		var temp_star_x = temp_star_position_radius * temp_star_position_vector[0];
		var temp_star_y = temp_star_position_radius * temp_star_position_vector[1];
		var temp_star_z = temp_star_position_radius * temp_star_position_vector[2];
		
		// Iterate through Icosphere Triangles and assemble Vertex Buffer
		var temp_triangle_index = 0;
		var temp_triangle_count = array_length(CelestialSimulator.background_star_sphere.triangles);
		
		repeat (temp_triangle_count)
		{
			// Retrieve Triangle Data
			var temp_triangle = CelestialSimulator.background_star_sphere.triangles[temp_triangle_index];
			
			// Obtain Triangle Vertex Positions
			var temp_triangle1_pos = CelestialSimulator.background_star_sphere.vertices[temp_triangle[0]];
			var temp_triangle2_pos = CelestialSimulator.background_star_sphere.vertices[temp_triangle[1]];
			var temp_triangle3_pos = CelestialSimulator.background_star_sphere.vertices[temp_triangle[2]];
			
			// Create first Triangle Vertex Data
			vertex_position_3d(temp_background_stars_vertex_buffer, temp_triangle1_pos[0] * temp_star_radius + temp_star_x, temp_triangle1_pos[1] * temp_star_radius + temp_star_y, temp_triangle1_pos[2] * temp_star_radius + temp_star_z);
			vertex_color(temp_background_stars_vertex_buffer, temp_star_color, temp_star_alpha);
			
			// Create second Triangle Vertex Data
			vertex_position_3d(temp_background_stars_vertex_buffer, temp_triangle2_pos[0] * temp_star_radius + temp_star_x, temp_triangle2_pos[1] * temp_star_radius + temp_star_y, temp_triangle2_pos[2] * temp_star_radius + temp_star_z);
			vertex_color(temp_background_stars_vertex_buffer, temp_star_color, temp_star_alpha);
			
			// Create third Triangle Vertex Data
			vertex_position_3d(temp_background_stars_vertex_buffer, temp_triangle3_pos[0] * temp_star_radius + temp_star_x, temp_triangle3_pos[1] * temp_star_radius + temp_star_y, temp_triangle3_pos[2] * temp_star_radius + temp_star_z);
			vertex_color(temp_background_stars_vertex_buffer, temp_star_color, temp_star_alpha);
			
			// Increment Triangle Index
			temp_triangle_index++;
		}
	}
	
	// Finish Initializing Vertex Buffer
	vertex_end(temp_background_stars_vertex_buffer);
	vertex_freeze(temp_background_stars_vertex_buffer);
	
	// Index Background Stars Vertex Buffer within Celestial Simulator's Solar Systems Array
	CelestialSimulator.solar_systems_background_stars_vertex_buffer[temp_solar_system_index] = temp_background_stars_vertex_buffer;
}
#endregion

#region Choreography Functions
// Choreography Functions
calculate_celestial_battle_choreography_stack = function()
{
	// Battle Combat Unit Choreography Calculation Behaviour
	var temp_battle_combat_unit_count = array_length(CelestialSimulator.sub_object_selected_instance.battle_combat_units);
	var temp_battle_combat_unit_index = temp_battle_combat_unit_count - 1;
	
	repeat (temp_battle_combat_unit_count)
	{
		// Establish Combat Unit Instance & Combat Unit Type Struct
		var temp_combat_unit_instance = CelestialSimulator.sub_object_selected_instance.battle_combat_units[temp_battle_combat_unit_index];
		var temp_combat_unit_struct = global.celestial_combat_units[temp_combat_unit_instance.combat_unit_type];
		
		// Establish Combat Unit Draw Variables
		var temp_combat_unit_xscale = 1;
		
		// Combat Unit Animation State Choreography Pre-Calc Behaviour
		switch (temp_combat_unit_instance.animation_state)
		{
			case CelestialCombatUnitAnimationState.EntryDelayed:
				// Decrement Battle Choreography Actors Index
				temp_battle_combat_unit_index--;
				
				// Skip Choreography Actor
				continue;
			case CelestialCombatUnitAnimationState.Exit:
				// Check if Combat Unit's Leave Animation has started
				if (temp_combat_unit_instance.combat_exiting_delay_duration <= 0)
				{
					// Reverse Combat Unit's Facing Direction
					temp_combat_unit_xscale = -1;
				}
				break;
			case CelestialCombatUnitAnimationState.Entry:
			case CelestialCombatUnitAnimationState.ActionAttack:
			case CelestialCombatUnitAnimationState.ActionSupport:
			case CelestialCombatUnitAnimationState.Idle:
			default:
				break;
		}
		
		// Update Combat Unit's Facing Direction
		temp_combat_unit_instance.image_xscale = temp_combat_unit_instance.draw_xscale * temp_combat_unit_xscale;
		
		// Update Combat Unit's Color & Transparency
		temp_combat_unit_instance.image_blend = instance_exists(temp_combat_unit_instance.unit_instance) ? temp_combat_unit_instance.unit_instance.image_blend : temp_combat_unit_instance.image_blend;
		temp_combat_unit_instance.image_alpha = temp_combat_unit_instance.draw_alpha;
		
		// Establish Combat Unit's Sprite Frame Count
		var temp_combat_unit_sprite_number = sprite_get_number(temp_combat_unit_instance.sprite_index);
		
		// Update Combat Unit Instance's Animation Frame Image Index
		temp_combat_unit_instance.draw_image_index_value += sprite_get_speed_real(temp_combat_unit_instance.sprite_index) * CelestialSimulator.global_clock_delta_time;
		temp_combat_unit_instance.draw_image_index_value = temp_combat_unit_instance.draw_image_index_value mod temp_combat_unit_sprite_number;
		temp_combat_unit_instance.image_index = floor(temp_combat_unit_instance.draw_image_index_value);
		
		// Check if Combat Unit has an Item Equipped - Update Combat Unit Instance's Equipped Item Behaviour
		if (temp_combat_unit_instance.item_inventory_index != -1 and temp_combat_unit_instance.item_inventory[temp_combat_unit_instance.item_inventory_index].item != -1)
		{
			// Establish Combat Unit Instance's Equipped Combat Item Struct
			var temp_combat_unit_item_struct = global.celestial_combat_items[temp_combat_unit_instance.item_inventory[temp_combat_unit_instance.item_inventory_index].item];
			
			// Calculate Combat Unit's Item Pivot
			temp_combat_unit_instance.item_pivot_x = lerp(temp_combat_unit_struct.unit_item_pivot_x, temp_combat_unit_struct.unit_item_aim_pivot_x, temp_combat_unit_instance.item_aim) * temp_combat_unit_instance.image_xscale;
			temp_combat_unit_instance.item_pivot_y = lerp(temp_combat_unit_struct.unit_item_pivot_y, temp_combat_unit_struct.unit_item_aim_pivot_y, temp_combat_unit_instance.item_aim);
			
			// Pre-calc Combat Unit's Item Angle
			rot_prefetch(temp_combat_unit_instance.item_angle);
			
			// Calculate Combat Unit's Item Offset from Item Recoil
			temp_combat_unit_instance.item_offset_x = rot_point_x(temp_combat_unit_instance.item_horizontal_recoil, temp_combat_unit_instance.item_vertical_recoil);
			temp_combat_unit_instance.item_offset_y = rot_point_y(temp_combat_unit_instance.item_horizontal_recoil, temp_combat_unit_instance.item_vertical_recoil);
			
			// Calculate Combat Unit's Item Muzzle Offset
			temp_combat_unit_instance.item_muzzle_offset_x = rot_point_x(temp_combat_unit_item_struct.item_muzzle_x, temp_combat_unit_item_struct.item_muzzle_y * temp_combat_unit_instance.image_xscale);
			temp_combat_unit_instance.item_muzzle_offset_y = rot_point_y(temp_combat_unit_item_struct.item_muzzle_x, temp_combat_unit_item_struct.item_muzzle_y * temp_combat_unit_instance.image_xscale);
			
			// Calculate Combat Unit's Item Vertical Bobbing Offset
			temp_combat_unit_instance.item_vertical_bobbing_y_offset = (cos((temp_combat_unit_instance.image_index / temp_combat_unit_sprite_number) * 2 * pi) + 1) * 0.5 * temp_combat_unit_instance.item_vertical_bobbing_height;
		}
		
		// Calculate and Update Combat Unit Instance's Vertical Depth
		var temp_combat_unit_depth_calculation_y = temp_combat_unit_instance.y;
		temp_combat_unit_instance.vertical_depth = inverse_lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_combat_unit_depth_calculation_y, false);
		
		// Add Combat Unit to the Battle's Choreography Stack
		array_push(CelestialSimulator.battle_choreography_stack, temp_combat_unit_instance);
		
		// Decrement Battle Combat Unit Index
		temp_battle_combat_unit_index--;
	}
	
	// Battle Combat Action Choreography Calculation Behaviour
	var temp_battle_combat_action_count = array_length(CelestialSimulator.sub_object_selected_instance.battle_combat_actions);
	var temp_battle_combat_action_index = temp_battle_combat_action_count - 1;
	
	repeat (temp_battle_combat_action_count)
	{
		// Establish Combat Action Instance
		var temp_combat_action_instance = CelestialSimulator.sub_object_selected_instance.battle_combat_actions[temp_battle_combat_action_index];
		
		// Establish Combat Action Variables
		var temp_combat_action_depth_calculation_y = temp_combat_action_instance.y;
		
		// Perform Combat Action's Behaviour based on their Choreography Stack Type
		switch (temp_combat_action_instance.choreography_stack_type)
		{
			case CelestialBattleChoreographyStackType.LinearProjectile:
				// Update Linear Projectile's Depth Calculation Value
				temp_combat_action_depth_calculation_y = temp_combat_action_instance.vertical_depth_y + temp_combat_action_instance.vertical_depth_offset;
				break;
			case CelestialBattleChoreographyStackType.ArcProjectile:
				// Update Arc Projectile's Rotation
				temp_combat_action_instance.image_angle = point_direction(temp_combat_action_instance.arc_projectile_old_x, temp_combat_action_instance.arc_projectile_old_y, temp_combat_action_instance.arc_projectile_new_x, temp_combat_action_instance.arc_projectile_new_y);
				
				// Update Arc Projectile's Depth Calculation Value
				var temp_arc_projectile_vertical_depth_y = lerp(temp_combat_action_instance.arc_projectile_start_vertical_depth_y, temp_combat_action_instance.arc_projectile_end_vertical_depth_y, temp_combat_action_instance.action_progress);
				temp_combat_action_depth_calculation_y = temp_arc_projectile_vertical_depth_y + temp_combat_action_instance.vertical_depth_offset;
				break;
			case CelestialBattleChoreographyStackType.Hitmarker:
				// Update Hitmarker's Depth Calculation Value
				temp_combat_action_depth_calculation_y = temp_combat_action_instance.vertical_depth_y + temp_combat_action_instance.vertical_depth_offset;
				break;
			case CelestialBattleChoreographyStackType.SmokeParticle:
				// Update Smoke Particle's Depth Calculation Value
				temp_combat_action_depth_calculation_y = temp_combat_action_instance.vertical_depth_y + temp_combat_action_instance.vertical_depth_offset;
				break;
			case CelestialBattleChoreographyStackType.PhysicsBody:
				// Update Physics Body's Depth Calculation Value
				temp_combat_action_depth_calculation_y = temp_combat_action_instance.vertical_depth_y + temp_combat_action_instance.vertical_depth_offset;
				
				// Check if Physics Body's Aerial Rotation Behaviour is linked to Movement Behaviour
				if (!temp_combat_action_instance.physics_body_grounded and temp_combat_action_instance.physics_body_aerial_rotate_with_movement_direction)
				{
					// Update Aerial Physics Body's Rotation relative to Movement Direction
					temp_combat_action_instance.image_angle = point_direction(temp_combat_action_instance.physics_body_old_x, temp_combat_action_instance.physics_body_old_y, temp_combat_action_instance.physics_body_new_x, temp_combat_action_instance.physics_body_new_y);
					temp_combat_action_instance.image_angle += temp_combat_action_instance.image_xscale > 0 ? 180 : 0;
				}
				break;
			case CelestialBattleChoreographyStackType.Prop:
			case CelestialBattleChoreographyStackType.PropDisappear:
			case CelestialBattleChoreographyStackType.PropAnimation:
				// Update Prop's Depth Calculation Value
				temp_combat_action_depth_calculation_y += temp_combat_action_instance.vertical_depth_offset;
				break;
			default:
				break;
		}
		
		// Calculate and Update Combat Action Instance's Vertical Depth
		temp_combat_action_instance.vertical_depth = inverse_lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_combat_action_depth_calculation_y, false);
		
		// Add Combat Action to the Battle's Choreography Stack
		array_push(CelestialSimulator.battle_choreography_stack, temp_combat_action_instance);
		
		// Decrement Battle Combat Action Index
		temp_battle_combat_action_index--;
	}
	
	// Depth Sort the Celestial Simulator's Battle Choreography Stack by Vertical Depth
	array_sort(CelestialSimulator.battle_choreography_stack, CelestialSimulator.battle_choreography_stack_depth_sort);
}

render_celestial_battle_choreography_stack = function()
{
	// Reset Draw Variables
	draw_set_alpha(1);
	draw_set_color(c_white);
	
	// Iterate through Combat Grid's Columns
	var temp_combat_grid_column_index = 0;
	
	repeat (CelestialBattleCombatGridColumns)
	{
		// Iterate through Combat Grid's Rows
		var temp_combat_grid_row_index = 0;
		
		repeat (CelestialBattleCombatGridRows)
		{
			// Establish Celestial Simulator's Combat Grid Tile Structs
			var temp_tile_a = array_get(CelestialSimulator.battle_combat_grid_a_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			var temp_tile_b = array_get(CelestialSimulator.battle_combat_grid_b_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			
			// Establish Celestial Battle Instance's Combat Grid Tile Structs
			var temp_battle_combat_grid_tile_a = array_get(CelestialSimulator.sub_object_selected_instance.battle_combat_grid_a_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			var temp_battle_combat_grid_tile_b = array_get(CelestialSimulator.sub_object_selected_instance.battle_combat_grid_b_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			
			// Establish Celestial Simulator's Left-Side Combat Grid Tile Vertex Positions
			var temp_left_tile_ax = temp_tile_a.tile_ax;
			var temp_left_tile_ay = temp_tile_a.tile_ay;
			
			var temp_left_tile_bx = temp_tile_a.tile_bx;
			var temp_left_tile_by = temp_tile_a.tile_by;
			
			var temp_left_tile_cx = temp_tile_a.tile_cx;
			var temp_left_tile_cy = temp_tile_a.tile_cy;
			
			var temp_left_tile_dx = temp_tile_a.tile_dx;
			var temp_left_tile_dy = temp_tile_a.tile_dy;
			
			// Check to Perform Battle Actor's Entry Animation
			if (temp_battle_combat_grid_tile_a.tile_alpha < 1)
			{
				// Establish Battle Actor Entry or Exit Animation Value
				var temp_left_tile_lerp_value = power(temp_battle_combat_grid_tile_a.tile_alpha, 0.8);
				
				// Update Battle Tile Vertex Positions to Lerp from Tile Center
				temp_left_tile_ax = lerp(temp_tile_a.tile_x, temp_tile_a.tile_ax, temp_left_tile_lerp_value);
				temp_left_tile_ay = lerp(temp_tile_a.tile_y, temp_tile_a.tile_ay, temp_left_tile_lerp_value);
				
				temp_left_tile_bx = lerp(temp_tile_a.tile_x, temp_tile_a.tile_bx, temp_left_tile_lerp_value);
				temp_left_tile_by = lerp(temp_tile_a.tile_y, temp_tile_a.tile_by, temp_left_tile_lerp_value);
				
				temp_left_tile_cx = lerp(temp_tile_a.tile_x, temp_tile_a.tile_cx, temp_left_tile_lerp_value);
				temp_left_tile_cy = lerp(temp_tile_a.tile_y, temp_tile_a.tile_cy, temp_left_tile_lerp_value);
				
				temp_left_tile_dx = lerp(temp_tile_a.tile_x, temp_tile_a.tile_dx, temp_left_tile_lerp_value);
				temp_left_tile_dy = lerp(temp_tile_a.tile_y, temp_tile_a.tile_dy, temp_left_tile_lerp_value);
				
				// Draw Set Actor Entry Animation Battle Tiles' Color
				draw_set_color(merge_color(c_black, c_white, temp_left_tile_lerp_value));
			}
			else
			{
				// Draw Set Color as White - For the Battle Tiles' Color
				draw_set_color(c_white);
			}
			
			// Draw Left-Side Combat Grid Tile
			draw_triangle(temp_left_tile_ax, temp_left_tile_ay, temp_left_tile_bx, temp_left_tile_by, temp_left_tile_cx, temp_left_tile_cy, false);
			draw_triangle(temp_left_tile_bx, temp_left_tile_by, temp_left_tile_cx, temp_left_tile_cy, temp_left_tile_dx, temp_left_tile_dy, false);
			
			// Establish Celestial Simulator's Right-Side Combat Grid Tile Vertex Positions
			var temp_right_tile_ax = temp_tile_b.tile_ax;
			var temp_right_tile_ay = temp_tile_b.tile_ay;
			
			var temp_right_tile_bx = temp_tile_b.tile_bx;
			var temp_right_tile_by = temp_tile_b.tile_by;
			
			var temp_right_tile_cx = temp_tile_b.tile_cx;
			var temp_right_tile_cy = temp_tile_b.tile_cy;
			
			var temp_right_tile_dx = temp_tile_b.tile_dx;
			var temp_right_tile_dy = temp_tile_b.tile_dy;
			
			// Check to Perform Battle Actor's Entry Animation
			if (temp_battle_combat_grid_tile_b.tile_alpha < 1)
			{
				// Establish Battle Actor Entry or Exit Animation Value
				var temp_right_tile_lerp_value = power(temp_battle_combat_grid_tile_b.tile_alpha, 0.8);
				
				// Update Battle Tile Vertex Positions to Lerp from Tile Center
				temp_right_tile_ax = lerp(temp_tile_b.tile_x, temp_tile_b.tile_ax, temp_right_tile_lerp_value);
				temp_right_tile_ay = lerp(temp_tile_b.tile_y, temp_tile_b.tile_ay, temp_right_tile_lerp_value);
				
				temp_right_tile_bx = lerp(temp_tile_b.tile_x, temp_tile_b.tile_bx, temp_right_tile_lerp_value);
				temp_right_tile_by = lerp(temp_tile_b.tile_y, temp_tile_b.tile_by, temp_right_tile_lerp_value);
				
				temp_right_tile_cx = lerp(temp_tile_b.tile_x, temp_tile_b.tile_cx, temp_right_tile_lerp_value);
				temp_right_tile_cy = lerp(temp_tile_b.tile_y, temp_tile_b.tile_cy, temp_right_tile_lerp_value);
				
				temp_right_tile_dx = lerp(temp_tile_b.tile_x, temp_tile_b.tile_dx, temp_right_tile_lerp_value);
				temp_right_tile_dy = lerp(temp_tile_b.tile_y, temp_tile_b.tile_dy, temp_right_tile_lerp_value);
				
				// Draw Set Actor Entry Animation Battle Tiles' Color
				draw_set_color(merge_color(c_black, c_white, temp_right_tile_lerp_value));
			}
			else
			{
				// Draw Set Color as White - For the Battle Tiles' Color
				draw_set_color(c_white);
			}
			
			// Draw Right-Side Combat Grid Tile
			draw_triangle(temp_right_tile_ax, temp_right_tile_ay, temp_right_tile_bx, temp_right_tile_by, temp_right_tile_cx, temp_right_tile_cy, false);
			draw_triangle(temp_right_tile_bx, temp_right_tile_by, temp_right_tile_cx, temp_right_tile_cy, temp_right_tile_dx, temp_right_tile_dy, false);
			
			// Increment Combat Grid's Row Index
			temp_combat_grid_row_index++;
		}
		
		// Increment Combat Grid's Column Index
		temp_combat_grid_column_index++;
	}
	
	// Iterate through Battle's Choreography Stack
	var temp_battle_choreography_stack_count = array_length(CelestialSimulator.battle_choreography_stack);
	var temp_battle_choreography_stack_index = 0;
	
	repeat (temp_battle_choreography_stack_count)
	{
		// Establish Choreography Stack Object Struct
		var temp_stack_obj = CelestialSimulator.battle_choreography_stack[temp_battle_choreography_stack_index];
		
		// Perform Choreography Stack Object Rendering Behaviour based on Stack Object's Choreography Stack Type
		switch (temp_stack_obj.choreography_stack_type)
		{
			case CelestialBattleChoreographyStackType.CombatUnit:
				// Calculate Combat Unit's Sprite Vertical Offset
				var temp_combat_unit_sprite_vertical_offset = -sprite_get_yoffset(temp_stack_obj.sprite_index) + sprite_get_bbox_top(temp_stack_obj.sprite_index);
				
				// Draw Combat Unit
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, 1, 0, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				
				// Check if Combat Unit has a Combat Item Equipped
				if (temp_stack_obj.item_inventory_index != -1 and temp_stack_obj.item_inventory[temp_stack_obj.item_inventory_index].item != -1)
				{
					// Establish Combat Unit's Equipped Combat Item Struct
					var temp_combat_unit_item_struct = global.celestial_combat_items[temp_stack_obj.item_inventory[temp_stack_obj.item_inventory_index].item];
					
					// Calculate Combat Unit's Item Position (with Horizontal & Vertical Position Recoil)
					var temp_item_x = temp_stack_obj.x + temp_stack_obj.item_pivot_x + temp_stack_obj.item_offset_x;
					var temp_item_y = temp_stack_obj.y + temp_stack_obj.item_pivot_y + temp_stack_obj.item_offset_y + temp_stack_obj.item_vertical_bobbing_y_offset;
					
					// Calculate Combat Unit's Item Angle (with Angular Recoil)
					var temp_item_angle = temp_stack_obj.item_angle + temp_stack_obj.item_angle_recoil;
					
					// Draw Combat Unit's Equipped Combat Item
					if (temp_combat_unit_item_struct.item_render)
					{
						draw_sprite_ext(temp_stack_obj.item_sprite, 1, temp_item_x, temp_item_y, 1, temp_stack_obj.image_xscale, temp_item_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					}
					
					// Check if Combat Unit's Equipped Item has a Muzzle Emission Effect active
					if (temp_stack_obj.item_muzzle_emission_duration > 0 and temp_combat_unit_item_struct.item_muzzle_emission_sprite != -1)
					{
						// Find Combat Item's Muzzle Position
						var temp_item_muzzle_x = temp_item_x + temp_stack_obj.item_muzzle_offset_x;
						var temp_item_muzzle_y = temp_item_y + temp_stack_obj.item_muzzle_offset_y;
						
						// Draw Combat Item's Muzzle Emission Effect
						draw_sprite_ext(temp_combat_unit_item_struct.item_muzzle_emission_sprite, temp_stack_obj.item_muzzle_emission_image_index, temp_item_muzzle_x, temp_item_muzzle_y, 1, temp_stack_obj.item_muzzle_emission_yscale, temp_item_angle, c_white, 1);
					}
				}
				
				// Unit Emotion Sprite Animation Rendering Behaviour
				if (instance_exists(temp_stack_obj.unit_instance) and temp_stack_obj.unit_instance.emotion_sprite_index != -1)
				{
					// Unit Emotion Animation Draw Sprite Behaviour
					draw_sprite_ext(temp_stack_obj.unit_instance.emotion_sprite_index, temp_stack_obj.unit_instance.emotion_image_index, temp_stack_obj.x, temp_stack_obj.y + temp_combat_unit_sprite_vertical_offset, 1, 1, 0, c_white, temp_stack_obj.image_alpha);
				}
				/*
				else if (temp_stack_obj.combat_unit_action_exhaustion > 0 and temp_stack_obj.animation_state == CelestialCombatUnitAnimationState.Idle)
				{
					//
					var temp_action_timer_bar_value = 1 - clamp(temp_stack_obj.combat_unit_action_exhaustion / 10, 0, 1);
					
					//
					var temp_action_timer_rect_w = 22;
					var temp_action_timer_rect_h = 1;
					
					var temp_action_timer_rect_h_offset = -4;
					
					//
					var temp_action_timer_rect_x1 = temp_stack_obj.x - (temp_action_timer_rect_w * 0.5);
					var temp_action_timer_rect_y1 = temp_stack_obj.y + temp_combat_unit_sprite_vertical_offset - temp_action_timer_rect_h + temp_action_timer_rect_h_offset;
					var temp_action_timer_rect_x2 = temp_stack_obj.x + (temp_action_timer_rect_w * 0.5);
					var temp_action_timer_rect_y2 = temp_stack_obj.y + temp_combat_unit_sprite_vertical_offset + temp_action_timer_rect_h_offset;
					
					var temp_action_timer_rect_xvalue = temp_stack_obj.x - (temp_action_timer_rect_w * 0.5) + (temp_action_timer_rect_w * temp_action_timer_bar_value);
					
					//
					draw_set_alpha(temp_stack_obj.image_alpha);
					
					//
					draw_set_color(c_white);
					draw_rectangle(temp_action_timer_rect_x1 - 2, temp_action_timer_rect_y1 - 2, temp_action_timer_rect_x2 + 2, temp_action_timer_rect_y2 + 2, false);
					draw_set_color(c_black);
					draw_rectangle(temp_action_timer_rect_x1 - 1, temp_action_timer_rect_y1 - 1, temp_action_timer_rect_x2 + 1, temp_action_timer_rect_y2 + 1, false);
					
					//
					draw_set_color(c_white);
					draw_rectangle(temp_action_timer_rect_x1, temp_action_timer_rect_y1, temp_action_timer_rect_xvalue, temp_action_timer_rect_y2, false);
				}
				*/
				break;
			case CelestialBattleChoreographyStackType.LinearProjectile:
				// Set Linear Projectile's Transparency
				draw_set_alpha(temp_stack_obj.linear_projectile_alpha);
				
				// Draw Linear Projectile's Line Width with Black Outline
				draw_line_width_color(temp_stack_obj.linear_projectile_start_x, temp_stack_obj.linear_projectile_start_y, temp_stack_obj.linear_projectile_end_x, temp_stack_obj.linear_projectile_end_y, temp_stack_obj.linear_projectile_width + 2, c_black, c_black);
				draw_line_width_color(temp_stack_obj.linear_projectile_start_x, temp_stack_obj.linear_projectile_start_y, temp_stack_obj.linear_projectile_end_x, temp_stack_obj.linear_projectile_end_y, temp_stack_obj.linear_projectile_width, temp_stack_obj.image_blend, temp_stack_obj.image_blend);
				break;
			case CelestialBattleChoreographyStackType.ArcProjectile:
				// Draw Arc Projectile
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				break;
			case CelestialBattleChoreographyStackType.Hitmarker:
				// Draw Hitmarker
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				break;
			case CelestialBattleChoreographyStackType.SmokeParticle:
				// Enable Celestial Combat Vertical Fade Shader
				shader_set(shd_celestial_combat_vertical_fade);
				
				// Set Celestial Combat Vertical Fade Shader Fade Properties
				shader_set_uniform_f(CelestialSimulator.combat_vertical_fade_shader_fade_position_index, temp_stack_obj.y + temp_stack_obj.smoke_particle_vertical_fade_offset);
				shader_set_uniform_f(CelestialSimulator.combat_vertical_fade_shader_fade_length_index, temp_stack_obj.smoke_particle_vertical_fade_length);
				shader_set_uniform_f(CelestialSimulator.combat_vertical_fade_shader_fade_direction_index, temp_stack_obj.smoke_particle_vertical_fade_direction);
				
				// Iterate through Smoke Particle Combat Action Instance's Smoke Particle Array to render Smoke Particles as a Layer
				var temp_smoke_particle_index = 0;
				
				repeat (temp_stack_obj.smoke_particle_count)
				{
					// Check if Smoke Particle's Rendering is Enabled
					if (!temp_stack_obj.smoke_particle_render[temp_smoke_particle_index])
					{
						// Increment Smoke Particle Index
						temp_smoke_particle_index++;
						
						// Skip Smoke Particle's Render Behaviour
						continue;
					}
					
					// Establish Smoke Particle's Draw Variables
					var temp_smoke_particle_image_index = temp_stack_obj.smoke_particle_image_index[temp_smoke_particle_index];
					var temp_smoke_particle_x = temp_stack_obj.smoke_particle_x[temp_smoke_particle_index] + temp_stack_obj.x;
					var temp_smoke_particle_y = temp_stack_obj.smoke_particle_y[temp_smoke_particle_index] + temp_stack_obj.y;
					var temp_smoke_particle_xscale = temp_stack_obj.smoke_particle_xscale[temp_smoke_particle_index];
					var temp_smoke_particle_yscale = temp_stack_obj.smoke_particle_yscale[temp_smoke_particle_index];
					var temp_smoke_particle_angle = temp_stack_obj.smoke_particle_angle[temp_smoke_particle_index];
					var temp_smoke_particle_color = temp_stack_obj.smoke_particle_color[temp_smoke_particle_index];
					var temp_smoke_particle_alpha = temp_stack_obj.smoke_particle_alpha[temp_smoke_particle_index];
					
					// Draw Smoke Particle
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_smoke_particle_image_index, temp_smoke_particle_x, temp_smoke_particle_y, temp_smoke_particle_xscale, temp_smoke_particle_yscale, temp_smoke_particle_angle, temp_smoke_particle_color, temp_smoke_particle_alpha);
					
					// Increment Smoke Particle Index
					temp_smoke_particle_index++;
				}
				
				// Reset Shader
				shader_reset();
				break;
			case CelestialBattleChoreographyStackType.PhysicsBody:
				// Draw Physics Body
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				break;
			case CelestialBattleChoreographyStackType.PropDisappear:
				// Draw Prop Disappear Effect
				if (temp_stack_obj.action_timer <= temp_stack_obj.disappear_duration)
				{
					// Save Current GPU State
					gpu_push_state();
					
					// Set Additive Blendmode for Disappear Effect
					gpu_set_blendmode(bm_add);
					
					// Draw Prop Disappear's White Outline
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x - 1, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y - 1, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x + 1, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y + 1, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					
					// Draw Prop Disappear Sprite
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
					
					// Load Previous GPU State
					gpu_pop_state();
				}
				else
				{
					// Draw Prop Disappear Sprite
					draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				}
				break;
			case CelestialBattleChoreographyStackType.PropAnimation:
				// Update Prop Animation's Image Index
				temp_stack_obj.image_index = max(floor(temp_stack_obj.animation_image_value mod temp_stack_obj.animation_image_count), 0);
				
				// Draw Prop Animation
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				break;
			case CelestialBattleChoreographyStackType.Prop:
				// Draw Prop
				draw_sprite_ext(temp_stack_obj.sprite_index, temp_stack_obj.image_index, temp_stack_obj.x, temp_stack_obj.y, temp_stack_obj.image_xscale, temp_stack_obj.image_yscale, temp_stack_obj.image_angle, temp_stack_obj.image_blend, temp_stack_obj.image_alpha);
				break;
			default:
				break;
		}
		
		// Increment Battle Choreography Stack Index
		temp_battle_choreography_stack_index++;
	}
	
	// Reset Draw Variables
	draw_set_alpha(1);
	draw_set_color(c_white);
}

calculate_celestial_battle_vertex_positions = function()
{
	// Check if Celestial Simulator's Combat Grid has been Calculated
	if (CelestialSimulator.battle_combat_grid_calc)
	{
		// Early Return
		return;
	}
	
	// Calculate Battle's Trapezoidal Shaped Platform Vertex Positions
	var temp_battle_platform_ax = (GameManager.game_width * 0.5) - (CelestialSimulator.battle_platform_top_horizontal_width * 0.5);
	var temp_battle_platform_ay = CelestialSimulator.battle_platform_top_vertical_position;
	
	var temp_battle_platform_bx = (GameManager.game_width * 0.5) + (CelestialSimulator.battle_platform_top_horizontal_width * 0.5);
	var temp_battle_platform_by = CelestialSimulator.battle_platform_top_vertical_position;
	
	var temp_battle_platform_cx = (GameManager.game_width * 0.5) - (CelestialSimulator.battle_platform_bottom_horizontal_width * 0.5);
	var temp_battle_platform_cy = CelestialSimulator.battle_platform_bottom_vertical_position;
	
	var temp_battle_platform_dx = (GameManager.game_width * 0.5) + (CelestialSimulator.battle_platform_bottom_horizontal_width * 0.5);
	var temp_battle_platform_dy = CelestialSimulator.battle_platform_bottom_vertical_position;
	
	// Calculate Battle Tile Width & Height
	var temp_battle_row_count = (CelestialBattleCombatGridColumns * 2) + 1;
	var temp_battle_tile_width = 1 / temp_battle_row_count;
	var temp_battle_tile_height = 1 / CelestialBattleCombatGridRows;
	
	// Iterate through Combat Grid's Columns
	var temp_combat_grid_column_index = 0;
	
	repeat (CelestialBattleCombatGridColumns)
	{
		// Retrieve Combat Grid Column Arrays
		var temp_battle_combat_grid_column_a = CelestialSimulator.battle_combat_grid_a_structs[temp_combat_grid_column_index];
		var temp_battle_combat_grid_column_b = CelestialSimulator.battle_combat_grid_b_structs[temp_combat_grid_column_index];
		
		// Iterate through Combat Grid's Rows
		var temp_combat_grid_row_index = 0;
		
		repeat (CelestialBattleCombatGridRows)
		{
			// Calculate Battle Tile's Horizontal and Vertical Grid Position
			var temp_battle_platform_tile_left_w = CelestialBattleCombatGridColumns - 1 - temp_combat_grid_column_index;
			var temp_battle_platform_tile_right_w = CelestialBattleCombatGridColumns + 1 + temp_combat_grid_column_index;
			
			var temp_battle_platform_tile_h = temp_combat_grid_row_index;
			
			// Calculate the Battle Column's Vertical Alignment
			var temp_battle_column_start = 0.5 - (temp_battle_tile_height * CelestialBattleCombatGridRows * 0.5);
			
			// Calculate the Battle Tile's "Isosceles Trapezoid Perspective" Horizontal Linear Interpolation Values
			var temp_battle_tile_left_wa = temp_battle_platform_tile_left_w * temp_battle_tile_width + CelestialSimulator.battle_tile_padding_horizontal;
			var temp_battle_tile_left_wb = (temp_battle_platform_tile_left_w * temp_battle_tile_width) + temp_battle_tile_width - CelestialSimulator.battle_tile_padding_horizontal;
			
			var temp_battle_tile_right_wa = temp_battle_platform_tile_right_w * temp_battle_tile_width + CelestialSimulator.battle_tile_padding_horizontal;
			var temp_battle_tile_right_wb = (temp_battle_platform_tile_right_w * temp_battle_tile_width) + temp_battle_tile_width - CelestialSimulator.battle_tile_padding_horizontal;
			
			// Calculate the Battle Tile's "Isosceles Trapezoid Perspective" Vertical Linear Interpolation Values
			var temp_battle_tile_ha = temp_battle_column_start + (temp_battle_platform_tile_h * temp_battle_tile_height) + CelestialSimulator.battle_tile_padding_vertical;
			var temp_battle_tile_hb = temp_battle_column_start + (temp_battle_platform_tile_h * temp_battle_tile_height) + temp_battle_tile_height - CelestialSimulator.battle_tile_padding_vertical;
			
			// Calculate the Battle Tile's "Isosceles Trapezoid Perspective" Horizontal Vertex Positions on the Isosceles Trapezoid's Left and Right Sides
			var temp_battle_tile_left_wa_top = lerp(temp_battle_platform_ax, temp_battle_platform_bx, temp_battle_tile_left_wa);
			var temp_battle_tile_left_wa_bottom = lerp(temp_battle_platform_cx, temp_battle_platform_dx, temp_battle_tile_left_wa);
			
			var temp_battle_tile_right_wa_top = lerp(temp_battle_platform_ax, temp_battle_platform_bx, temp_battle_tile_right_wa);
			var temp_battle_tile_right_wa_bottom = lerp(temp_battle_platform_cx, temp_battle_platform_dx, temp_battle_tile_right_wa);
			
			var temp_battle_tile_left_wb_top = lerp(temp_battle_platform_ax, temp_battle_platform_bx, temp_battle_tile_left_wb);
			var temp_battle_tile_left_wb_bottom = lerp(temp_battle_platform_cx, temp_battle_platform_dx, temp_battle_tile_left_wb);
			
			var temp_battle_tile_right_wb_top = lerp(temp_battle_platform_ax, temp_battle_platform_bx, temp_battle_tile_right_wb);
			var temp_battle_tile_right_wb_bottom = lerp(temp_battle_platform_cx, temp_battle_platform_dx, temp_battle_tile_right_wb);
			
			// Calculate the Battle Tile's Vertex Positions
			var temp_battle_tile_left_ax = lerp(temp_battle_tile_left_wa_top, temp_battle_tile_left_wa_bottom, temp_battle_tile_ha);
			var temp_battle_tile_right_ax = lerp(temp_battle_tile_right_wa_top, temp_battle_tile_right_wa_bottom, temp_battle_tile_ha);
			var temp_battle_tile_ay = lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_battle_tile_ha);
			
			var temp_battle_tile_left_bx = lerp(temp_battle_tile_left_wb_top, temp_battle_tile_left_wb_bottom, temp_battle_tile_ha);
			var temp_battle_tile_right_bx = lerp(temp_battle_tile_right_wb_top, temp_battle_tile_right_wb_bottom, temp_battle_tile_ha);
			var temp_battle_tile_by = lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_battle_tile_ha);
			
			var temp_battle_tile_left_cx = lerp(temp_battle_tile_left_wa_top, temp_battle_tile_left_wa_bottom, temp_battle_tile_hb);
			var temp_battle_tile_right_cx = lerp(temp_battle_tile_right_wa_top, temp_battle_tile_right_wa_bottom, temp_battle_tile_hb);
			var temp_battle_tile_cy = lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_battle_tile_hb);
			
			var temp_battle_tile_left_dx = lerp(temp_battle_tile_left_wb_top, temp_battle_tile_left_wb_bottom, temp_battle_tile_hb);
			var temp_battle_tile_right_dx = lerp(temp_battle_tile_right_wb_top, temp_battle_tile_right_wb_bottom, temp_battle_tile_hb);
			var temp_battle_tile_dy = lerp(CelestialSimulator.battle_platform_top_vertical_position, CelestialSimulator.battle_platform_bottom_vertical_position, temp_battle_tile_hb);
			
			// Update Battle Tile's Draw Position
			var temp_battle_tile_left_x = round(lerp(temp_battle_tile_left_ax, temp_battle_tile_left_bx, 0.5));
			var temp_battle_tile_right_x = round(lerp(temp_battle_tile_right_ax, temp_battle_tile_right_bx, 0.5)) + 2;
			
			var temp_battle_tile_y = floor(lerp(temp_battle_tile_ay, temp_battle_tile_cy, 0.75));
			
			// If the Battle Tile's Horizontal Alignment is at the Right-Hand most side, Adjust the Battle Tile's Isosceles Trapezoid's Right Size by one pixel to the Left
			if (temp_combat_grid_column_index == CelestialBattleCombatGridColumns - 1)
			{
				temp_battle_tile_right_bx += -1;
				temp_battle_tile_right_dx += -1;
			}
			
			// Retrieve the Celestial Simulator's Combat Grid Tile Structs
			var temp_combat_grid_tile_struct_a = array_get(CelestialSimulator.battle_combat_grid_a_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			var temp_combat_grid_tile_struct_b = array_get(CelestialSimulator.battle_combat_grid_b_structs[temp_combat_grid_column_index], temp_combat_grid_row_index);
			
			// Update Left Tile Vertex Positions
			temp_combat_grid_tile_struct_a.tile_x = temp_battle_tile_left_x;
			temp_combat_grid_tile_struct_a.tile_y = temp_battle_tile_y;
			
			temp_combat_grid_tile_struct_a.tile_ax = temp_battle_tile_left_ax;
			temp_combat_grid_tile_struct_a.tile_ay = temp_battle_tile_ay;
			
			temp_combat_grid_tile_struct_a.tile_bx = temp_battle_tile_left_bx;
			temp_combat_grid_tile_struct_a.tile_by = temp_battle_tile_by;
			
			temp_combat_grid_tile_struct_a.tile_cx = temp_battle_tile_left_cx;
			temp_combat_grid_tile_struct_a.tile_cy = temp_battle_tile_cy;
			
			temp_combat_grid_tile_struct_a.tile_dx = temp_battle_tile_left_dx;
			temp_combat_grid_tile_struct_a.tile_dy = temp_battle_tile_dy;
			
			// Update Right Tile Vertex Positions
			temp_combat_grid_tile_struct_b.tile_x = temp_battle_tile_right_x;
			temp_combat_grid_tile_struct_b.tile_y = temp_battle_tile_y;
			
			temp_combat_grid_tile_struct_b.tile_ax = temp_battle_tile_right_ax;
			temp_combat_grid_tile_struct_b.tile_ay = temp_battle_tile_ay;
			
			temp_combat_grid_tile_struct_b.tile_bx = temp_battle_tile_right_bx;
			temp_combat_grid_tile_struct_b.tile_by = temp_battle_tile_by;
			
			temp_combat_grid_tile_struct_b.tile_cx = temp_battle_tile_right_cx;
			temp_combat_grid_tile_struct_b.tile_cy = temp_battle_tile_cy;
			
			temp_combat_grid_tile_struct_b.tile_dx = temp_battle_tile_right_dx;
			temp_combat_grid_tile_struct_b.tile_dy = temp_battle_tile_dy;
			
			// Increment Combat Grid's Row Index
			temp_combat_grid_row_index++;
		}
		
		// Increment Combat Grid's Column Index
		temp_combat_grid_column_index++;
	}
	
	// Toggle Celestial Simulator Combat Grid Calculated
	CelestialSimulator.battle_combat_grid_calc = true;
}
#endregion

#region Rendering Functions
// Rendering Functions
render_celestial_object_sub_object_layer = function(celestial_object, front_layer = true)
{
	// (Multiple Render Targets) Set Celestial Body Render, Diffuse, Emissive, & Atmospheric Depth Surfaces as Surface Targets
	surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
	surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
	surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
	surface_set_target_ext(3, CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
	
	// Reset Camera Orientation
	camera_set_view_mat(GameManager.camera_instance, GameManager.view_matrix);
	camera_set_proj_mat(GameManager.camera_instance, GameManager.projection_matrix);
	camera_apply(GameManager.camera_instance);
	
	// Reset Matrix World Identity
	matrix_set(matrix_world, GameManager.identity_matrix);
	
	// Enable Celestial Sprite Unlit Rendering Shader
	shader_set(shd_celestial_sprite_unlit);
	
	// Check if Celestial Simulator should Render the Miniature Version of the Sub Object's Sprite
	var temp_sub_object_miniature_icon = CelestialSimulator.camera_observing_instance_radius_offset_value > CelestialSimulator.camera_observing_instance_radius_offset_zoom_in_threshold or CelestialSimulator.camera_observing_instance != celestial_object;
	
	// Establish Sub Objects Arrays based on if Rendering the Front or Back Layer of the Celestial Object
	var temp_sub_objects_index_array = front_layer ? celestial_object.sub_objects_front_layer_index_array : celestial_object.sub_objects_back_layer_index_array;
	var temp_sub_objects_depth_array = front_layer ? celestial_object.sub_objects_front_layer_depth_array : celestial_object.sub_objects_back_layer_depth_array;
	var temp_sub_objects_instance_array = front_layer ? celestial_object.sub_objects_front_layer_instance_array : celestial_object.sub_objects_back_layer_instance_array;
	
	// Iterate through Celestial Object's Depth Sorted Celestial Sub Objects
	var temp_sub_object_index = 0;
	var temp_sub_object_count = array_length(temp_sub_objects_index_array);
	
	repeat (temp_sub_object_count)
	{
		// Find Celestial Object's Sub Object Index
		var temp_index = temp_sub_objects_index_array[temp_sub_object_index];
		
		// Find Celestial Object's Sub Object Depth & Instance from Sub Object Index
		var temp_instance = temp_sub_objects_instance_array[temp_index];
		
		var temp_depth = temp_sub_objects_depth_array[temp_index];
		var temp_depth_normalized = clamp(-temp_depth + celestial_object.render_depth_radius, 0, 2 * celestial_object.render_depth_radius);
		
		// Establish Sub Object's Unlit Sprite Index and Image Index
		var temp_sprite_index = temp_sub_object_miniature_icon and temp_instance != CelestialSimulator.sub_object_selected_instance ? temp_instance.miniature_sprite_index : temp_instance.sprite_index;
		var temp_image_index = temp_sub_object_miniature_icon and temp_instance != CelestialSimulator.sub_object_selected_instance ? 0 : temp_instance.image_index;
		
		// Calculate Sprite Vertical Offset
		var temp_sprite_vertical_offset = -sprite_get_yoffset(temp_sprite_index) + sprite_get_bbox_top(temp_sprite_index);
		
		// Establish Sub Object's Unlit Sprite Alpha
		var temp_alpha = temp_instance.image_alpha;
		
		// Check Celestial Sub Object's Sub Object Type to perform appropriate Render Behaviour
		switch (temp_instance.celestial_sub_object_type)
		{
			case CelestialSubObjectType.City:
			case CelestialSubObjectType.Unit:
			case CelestialSubObjectType.Battle:
				// Establish Sub Object's Unlit Sprite Alpha Transparency
				var temp_default_depth_alpha = inverse_lerp(celestial_object.render_depth_radius * CelestialSimulator.global_sub_objects_default_depth_transparent_end, celestial_object.render_depth_radius * CelestialSimulator.global_sub_objects_default_depth_transparent_start, temp_depth);
				temp_alpha *= power(temp_default_depth_alpha, 3);
				
				// Check if Celestial Sub Object's Sub Object Type is a Battle and is in the process of ending
				if (temp_instance.celestial_sub_object_type == CelestialSubObjectType.Battle and !temp_instance.battle_exists)
				{
					// Celestial Battles that are in the process of ending have their transparency reduced
					temp_alpha *= 0.65;
				}
				
				// Establish Sub Object's Unlit Sprite Shader Depth Rendering Properties
				shader_set_uniform_f(CelestialSimulator.celestial_sprite_unlit_shader_depth_index, temp_depth_normalized);
				break;
			case CelestialSubObjectType.Satellite:
				// Establish Sub Object's Unlit Sprite Alpha Transparency
				var temp_satellite_depth_alpha = inverse_lerp(celestial_object.render_depth_radius * CelestialSimulator.global_sub_objects_satellite_depth_transparent_end, celestial_object.render_depth_radius * CelestialSimulator.global_sub_objects_satellite_depth_transparent_start, temp_depth);
				temp_alpha *= power(temp_satellite_depth_alpha, 3);
				
				// Establish Sub Object's Unlit Sprite Shader Depth Rendering Properties
				shader_set_uniform_f(CelestialSimulator.celestial_sprite_unlit_shader_depth_index, temp_depth_normalized);
				break;
			case CelestialSubObjectType.None:
			default:
				// Sub Object Instance is Invalid - Skip Render
				break;
		}
		
		// Establish Sub Object's Unlit Sprite Shader Emissive Rendering Properties
		shader_set_uniform_f(CelestialSimulator.celestial_sprite_unlit_shader_emissive_index, temp_instance.emissive * temp_instance.emissive_multiplier);
		
		// Sub Object Draw Sprite Behaviour
		draw_sprite_ext(temp_sprite_index, temp_image_index, temp_instance.x, temp_instance.y, temp_instance.image_xscale, temp_instance.image_yscale, temp_instance.image_angle, temp_instance.image_blend, temp_alpha);
		
		// Celestial Unit UI Drawing Behaviour
		if (temp_instance.celestial_sub_object_type == CelestialSubObjectType.Unit)
		{
			// Unit Emotion Sprite Animation Rendering Behaviour
			if (!temp_sub_object_miniature_icon and temp_instance.emotion_sprite_index != -1)
			{
				// Unit Emotion Animation Draw Sprite Behaviour
				draw_sprite_ext(temp_instance.emotion_sprite_index, temp_instance.emotion_image_index, temp_instance.x, temp_instance.y + temp_sprite_vertical_offset, 1, 1, 0, c_white, temp_alpha);
			}
		}
		
		// Increment Celestial Object's Sub Object Index
		temp_sub_object_index++;
	}
	
	// Reset Shader
	shader_reset();
	
	// Reset Surface Target
	surface_reset_target();
}

render_celestial_battle_unit_connections_ui = function(celestial_object_instance)
{
	// Set Celestial Temporary Render Surface as Surface Targets
	surface_set_target(CelestialSimulator.temp_surface);
	
	// Reset Celestial Temporary Render Surface
	draw_clear_alpha(c_black, 0);
	
	// Reset Camera Orientation
	camera_set_view_mat(GameManager.camera_instance, GameManager.view_matrix);
	camera_set_proj_mat(GameManager.camera_instance, GameManager.projection_matrix);
	camera_apply(GameManager.camera_instance);
	
	// Reset Matrix World Identity
	matrix_set(matrix_world, GameManager.identity_matrix);
	
	// Iterate through and Draw all Battle Unit Connection Entries
	var temp_battle_unit_connection_entry_index = 0;
	
	repeat (celestial_object_instance.battle_unit_connection_entries)
	{
		// Find Battle Unit Connection Entry's Sorted Index
		var temp_battle_unit_connection_entry_sorted_index = celestial_object_instance.battle_unit_connection_depth_sorting_index_array[temp_battle_unit_connection_entry_index];
		
		// Find Battle Unit Connection Point Positions and Alphas
		var temp_point_a_position_x = celestial_object_instance.battle_unit_connection_point_a_position_x_array[temp_battle_unit_connection_entry_sorted_index];
		var temp_point_a_position_y = celestial_object_instance.battle_unit_connection_point_a_position_y_array[temp_battle_unit_connection_entry_sorted_index];
		var temp_point_a_alpha = celestial_object_instance.battle_unit_connection_point_a_alpha_array[temp_battle_unit_connection_entry_sorted_index];
		
		var temp_point_b_position_x = celestial_object_instance.battle_unit_connection_point_b_position_x_array[temp_battle_unit_connection_entry_sorted_index];
		var temp_point_b_position_y = celestial_object_instance.battle_unit_connection_point_b_position_y_array[temp_battle_unit_connection_entry_sorted_index];
		var temp_point_b_alpha = celestial_object_instance.battle_unit_connection_point_b_alpha_array[temp_battle_unit_connection_entry_sorted_index];
		
		// Find Battle Unit Connection Line Thickness
		var temp_thickness = celestial_object_instance.battle_unit_connection_thickness_array[temp_battle_unit_connection_entry_sorted_index];
		
		// Create Battle Unit Connection Point's Render Color based on the Point Alphas
		var temp_color_a = make_color_rgb(temp_point_a_alpha * 255, 0, 0);
		var temp_color_b = make_color_rgb(temp_point_b_alpha * 255, 0, 0);
		
		// Draw Line Width of the given Battle Unit Connection
		draw_line_width_color(temp_point_a_position_x, temp_point_a_position_y, temp_point_b_position_x, temp_point_b_position_y, temp_thickness, temp_color_a, temp_color_b);
		
		// Establish Unit Ellipse Horizontal and Vertical Radius Variables
		var temp_unit_ellipse_horizontal_radius = 6;
		var temp_unit_ellipse_vertical_radius = 3;
		
		// Establish Unit Ellipse Rectangular Dimension Variables
		var temp_unit_ellipse_left = temp_point_a_position_x - temp_unit_ellipse_horizontal_radius;
		var temp_unit_ellipse_top = temp_point_a_position_y - temp_unit_ellipse_vertical_radius;
		var temp_unit_ellipse_right = temp_point_a_position_x + temp_unit_ellipse_horizontal_radius;
		var temp_unit_ellipse_bottom = temp_point_a_position_y + temp_unit_ellipse_vertical_radius;
		
		// Draw a "Drop Shadow" Ellipse at the Unit's Position on the Celestial Object
		draw_ellipse_color(temp_unit_ellipse_left, temp_unit_ellipse_top, temp_unit_ellipse_right, temp_unit_ellipse_bottom, temp_color_b, temp_color_b, false);
		
		// Check to draw the Battle's "Drop Shadow" Ellipse
		if (celestial_object_instance.battle_unit_connection_draw_drop_shadow_array[temp_battle_unit_connection_entry_sorted_index])
		{
			// Establish Battle Ellipse Horizontal and Vertical Radius Variables
			var temp_battle_ellipse_horizontal_radius = 8;
			var temp_battle_ellipse_vertical_radius = 4;
			
			// Establish Battle Ellipse Rectangular Dimension Variables
			var temp_battle_ellipse_left = temp_point_b_position_x - temp_battle_ellipse_horizontal_radius;
			var temp_battle_ellipse_top = temp_point_b_position_y - temp_battle_ellipse_vertical_radius;
			var temp_battle_ellipse_right = temp_point_b_position_x + temp_battle_ellipse_horizontal_radius;
			var temp_battle_ellipse_bottom = temp_point_b_position_y + temp_battle_ellipse_vertical_radius;
			
			// Draw a "Drop Shadow" Ellipse at the Battle's Position on the Celestial Object
			draw_ellipse_color(temp_battle_ellipse_left, temp_battle_ellipse_top, temp_battle_ellipse_right, temp_battle_ellipse_bottom, temp_color_b, temp_color_b, false);
		}
		
		// Increment Battle Unit Connection Entry Index
		temp_battle_unit_connection_entry_index++;
	}
	
	// Reset Surface Target
	surface_reset_target();
	
	// (Multiple Render Targets) Set Celestial Body Render, Diffuse, & Emissive Surfaces as Surface Targets
	surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
	surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
	surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
	
	// Enable Celestial Path Unlit Rendering Shader
	shader_set(shd_celestial_path_unlit);
	
	// Establish Unlit Pathfinding Path Shader Depth Rendering Properties
	shader_set_uniform_f(CelestialSimulator.celestial_path_unlit_shader_depth_index, CelestialSimulator.camera_observing_instance.render_depth_radius);
	
	// Draw Celestial Temporary Render Surface to Observing Celestial Object Render
	draw_surface_ext(CelestialSimulator.temp_surface, 0, 0, 1, 1, 0, CelestialSimulator.battle_unit_connection_color, 1);
	
	// Reset Shader
	shader_reset();
	
	// Reset Surface Target
	surface_reset_target();
}

render_selected_unit_movement_path_ui = function()
{
	// Set Celestial Temporary Render Surface as Surface Targets
	surface_set_target(CelestialSimulator.temp_surface);
	
	// Reset Celestial Temporary Render Surface
	draw_clear_alpha(c_black, 0);
	
	// Reset Camera Orientation
	camera_set_view_mat(GameManager.camera_instance, GameManager.view_matrix);
	camera_set_proj_mat(GameManager.camera_instance, GameManager.projection_matrix);
	camera_apply(GameManager.camera_instance);
	
	// Reset Matrix World Identity
	matrix_set(matrix_world, GameManager.identity_matrix);
	
	// Iterate through and Draw all Selected Unit Movement Path Entries
	var temp_selected_unit_movement_path_entry_index = 0;
	
	repeat (CelestialSimulator.selected_unit_movement_path_entries)
	{
		// Find Selected Unit Movement Path Entry's Sorted Index
		var temp_selected_unit_movement_path_entry_sorted_index = CelestialSimulator.selected_unit_movement_path_depth_sorting_index_array[temp_selected_unit_movement_path_entry_index];
		
		// Find Selected Unit Movement Path Point Positions and Alphas
		var temp_movement_path_point_a_position_x = CelestialSimulator.selected_unit_movement_path_point_a_position_x_array[temp_selected_unit_movement_path_entry_sorted_index];
		var temp_movement_path_point_a_position_y = CelestialSimulator.selected_unit_movement_path_point_a_position_y_array[temp_selected_unit_movement_path_entry_sorted_index];
		var temp_movement_path_point_a_alpha = CelestialSimulator.selected_unit_movement_path_point_a_alpha_array[temp_selected_unit_movement_path_entry_sorted_index];
		
		var temp_movement_path_point_b_position_x = CelestialSimulator.selected_unit_movement_path_point_b_position_x_array[temp_selected_unit_movement_path_entry_sorted_index];
		var temp_movement_path_point_b_position_y = CelestialSimulator.selected_unit_movement_path_point_b_position_y_array[temp_selected_unit_movement_path_entry_sorted_index];
		var temp_movement_path_point_b_alpha = CelestialSimulator.selected_unit_movement_path_point_b_alpha_array[temp_selected_unit_movement_path_entry_sorted_index];
		
		// Create Selected Unit Movement Path Point's Render Color based on the Point Alphas
		var temp_movement_path_color_a = make_color_rgb(temp_movement_path_point_a_alpha * 255, 0, 0);
		var temp_movement_path_color_b = make_color_rgb(temp_movement_path_point_b_alpha * 255, 0, 0);
		
		// Draw Line Width of the given Path Points
		draw_line_width_color(temp_movement_path_point_a_position_x, temp_movement_path_point_a_position_y, temp_movement_path_point_b_position_x, temp_movement_path_point_b_position_y, 2, temp_movement_path_color_a, temp_movement_path_color_b);
		
		// Check if Path Entry is the Last Index in the Selected Unit's Movement Path Array
		if (temp_selected_unit_movement_path_entry_sorted_index == CelestialSimulator.selected_unit_movement_path_entries - 1)
		{
			// Establish Breathing Ellipse Horizontal and Vertical Radius Variables
			var temp_ellipse_horizontal_radius = CelestialSimulator.triangle_breath_value * 0.4 + 4;
			var temp_ellipse_vertical_radius = CelestialSimulator.triangle_breath_value * 0.3 + 2;
			
			// Establish Ellipse Rectangular Dimension Variables
			var temp_ellipse_left = temp_movement_path_point_b_position_x - temp_ellipse_horizontal_radius;
			var temp_ellipse_top = temp_movement_path_point_b_position_y - temp_ellipse_vertical_radius;
			var temp_ellipse_right = temp_movement_path_point_b_position_x + temp_ellipse_horizontal_radius;
			var temp_ellipse_bottom = temp_movement_path_point_b_position_y + temp_ellipse_vertical_radius;
			
			// Draw a "Shadowed" Ellipse at the end of the Movement Path
			draw_ellipse_color(temp_ellipse_left, temp_ellipse_top, temp_ellipse_right, temp_ellipse_bottom, temp_movement_path_color_b, temp_movement_path_color_b, false);
		}
		
		// Increment Movement Path Entry Index
		temp_selected_unit_movement_path_entry_index++;
	}
	
	// Reset Surface Target
	surface_reset_target();
	
	// (Multiple Render Targets) Set Celestial Body Render, Diffuse, & Emissive Surfaces as Surface Targets
	surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
	surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
	surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
	
	// Enable Celestial Path Unlit Rendering Shader
	shader_set(shd_celestial_path_unlit);
	
	// Establish Unlit Pathfinding Path Shader Depth Rendering Properties
	shader_set_uniform_f(CelestialSimulator.celestial_path_unlit_shader_depth_index, CelestialSimulator.camera_observing_instance.render_depth_radius);
	
	// Draw Celestial Temporary Render Surface to Observing Celestial Object Render
	draw_surface_ext(CelestialSimulator.temp_surface, 0, 0, 1, 1, 0, CelestialSimulator.selected_unit_movement_path_color, 1);
	
	// Reset Shader
	shader_reset();
	
	// Reset Surface Target
	surface_reset_target();
}

render_triangle_ui = function(triangle_x, triangle_y, triangle_alpha)
{
	// Establish Triangle Draw Position Variables
	var temp_tri_x = triangle_x - 1;
	var temp_tri_y = triangle_y + CelestialSimulator.triangle_offset - CelestialSimulator.triangle_breath_value;
	
	// Set Draw Transparency to Triangle's Alpha
	draw_set_alpha(triangle_alpha);
	
	// Draw Triangle's Black Outline
	draw_set_color(c_black);
	
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1 + 2, temp_tri_y + CelestialSimulator.tri_y_1 + 1, temp_tri_x + CelestialSimulator.tri_x_2 + 2, temp_tri_y + CelestialSimulator.tri_y_2 + 1, temp_tri_x + CelestialSimulator.tri_x_3 + 2, temp_tri_y + CelestialSimulator.tri_y_3 + 1, false);
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1 + 1, temp_tri_y + CelestialSimulator.tri_y_1 + 2, temp_tri_x + CelestialSimulator.tri_x_2 + 1, temp_tri_y + CelestialSimulator.tri_y_2 + 2, temp_tri_x + CelestialSimulator.tri_x_3 + 1, temp_tri_y + CelestialSimulator.tri_y_3 + 2, false);
	
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1 - 1, temp_tri_y + CelestialSimulator.tri_y_1, temp_tri_x + CelestialSimulator.tri_x_2 - 1, temp_tri_y + CelestialSimulator.tri_y_2, temp_tri_x + CelestialSimulator.tri_x_3 - 1, temp_tri_y + CelestialSimulator.tri_y_3, false);
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1 + 1, temp_tri_y + CelestialSimulator.tri_y_1, temp_tri_x + CelestialSimulator.tri_x_2 + 1, temp_tri_y + CelestialSimulator.tri_y_2, temp_tri_x + CelestialSimulator.tri_x_3 + 1, temp_tri_y + CelestialSimulator.tri_y_3, false);
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1, temp_tri_y + CelestialSimulator.tri_y_1 - 1, temp_tri_x + CelestialSimulator.tri_x_2, temp_tri_y + CelestialSimulator.tri_y_2 - 1, temp_tri_x + CelestialSimulator.tri_x_3, temp_tri_y + CelestialSimulator.tri_y_3 - 1, false);
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1, temp_tri_y + CelestialSimulator.tri_y_1 + 1, temp_tri_x + CelestialSimulator.tri_x_2, temp_tri_y + CelestialSimulator.tri_y_2 + 1, temp_tri_x + CelestialSimulator.tri_x_3, temp_tri_y + CelestialSimulator.tri_y_3 + 1, false);
	
	// Draw Triangle's Contrast Drop Shadow
	draw_set_color(c_gray);
	
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1 + 1, temp_tri_y + CelestialSimulator.tri_y_1 + 1, temp_tri_x + CelestialSimulator.tri_x_2 + 1, temp_tri_y + CelestialSimulator.tri_y_2 + 1, temp_tri_x + CelestialSimulator.tri_x_3 + 1, temp_tri_y + CelestialSimulator.tri_y_3 + 1, false);
	
	// Draw Triangle's Main Shape
	draw_set_color(c_white);
	
	draw_triangle(temp_tri_x + CelestialSimulator.tri_x_1, temp_tri_y + CelestialSimulator.tri_y_1, temp_tri_x + CelestialSimulator.tri_x_2, temp_tri_y + CelestialSimulator.tri_y_2, temp_tri_x + CelestialSimulator.tri_x_3, temp_tri_y + CelestialSimulator.tri_y_3, false);
	
	// Reset Draw Alpha
	draw_set_alpha(1);
}
#endregion

// Universe Campaign Generation
generate_default_solar_system = function()
{
	// Create Factions
	player_faction = instance_create_depth(0, 0, 0, oFactionMoralist);
	var temp_enemy_faction = instance_create_depth(0, 0, 0, oFactionNorthernBrigade);
	var temp_neutral_faction = instance_create_depth(0, 0, 0, oFactionSocialistCavass);
	
	// Initialize Hostilities between Factions
	celestial_faction_set_relationship(player_faction, temp_enemy_faction, CelestialFactionRelationshipType.Hostile);
	
	//
	camera_position_z = 0;
	
	//
	add_solar_system("grandmom", "Grandmother");
	add_celestial_object("grandmom", instance_create_depth(0, 0, 0, oSun, { image_blend: c_white, radius: 800 }));
	add_celestial_object("grandmom", instance_create_depth(0, 0, 0, oPlanet_Mom, {  image_blend: make_color_rgb(8, 0, 15), orbit_rotation: 270 }));
	//add_celestial_object("grandmom", instance_create_depth(0, 0, 0, oSun, { image_blend: c_red, radius: 60}));
	//add_celestial_object("grandmom", instance_create_depth(0, 0, 0, oPlanet, {  sprite_index: sDebug_Mother_MicroclimatesMap, clouds: false, ocean:false, sky: false, orbit_size: 200, orbit_speed: 0, orbit_rotation: 270, rotation_speed: 0.3 }));
	//add_celestial_object("grandmom", instance_create_depth(0, 0, 0, oMoon_Dad, {  image_blend: make_color_rgb(8, 0, 15) }));
	//create_celestial_shadows("grandmom", [ "planet_mom", "moon_dad" ]);
	generate_solar_system_background_stars_vertex_buffer("grandmom", 3000);
	
	//
	//voronoi_sphere_diagram(); 
	
	//
	var temp_mom = instance_find(oPlanet_Mom, 0);
	
	//show_debug_message();
	//celestial_climate_generate_context_cartography(temp_mom);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 0, 24, 360, 12);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 1, 24, 360, 12);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 2, 24, 360, 12);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 3, 24, 360, 12);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 4, 24, 360, 12);
	//celestial_generate_sunlight_exposure_maps(temp_mom, 5, 24, 360, 12);
	
	/*
	for (var n = 0; n < array_length(temp_mom.microclimate_name_array); n++)
	{
		show_debug_message($"{temp_mom.microclimate_name_array[n]} - pathfinding nodes count: {array_length(temp_mom.microclimate_pathfinding_nodes_array[n])}");
		for (var l = 0; l < array_length(temp_mom.microclimate_pathfinding_nodes_array[n]); l++)
		{
			show_debug_message($"		{array_get(temp_mom.microclimate_pathfinding_nodes_array[n], l)}");
		}
	}
	*/
	
	/*
	for (var i = 0; i < 9; i++)
	{
		add_solar_system($"grandmom_{i}", $"Grandmother_{i}");
		add_celestial_object($"grandmom_{i}", instance_create_depth(0, 0, 0, oPlanet_Mom, {  image_blend: make_color_rgb(8, 0, 15), radius: 200, ocean_elevation: 0.2, orbit_size: 5000, orbit_speed: 0.1, orbit_rotation: 270, rotation_speed: 0.3, clouds: true, sky: true}));
		add_celestial_object($"grandmom_{i}", instance_create_depth(0, 0, 0, oMoon_Dad, {  image_blend: make_color_rgb(8, 0, 15), orbit_size: 2200 }));
		add_celestial_object($"grandmom_{i}", instance_create_depth(0, 0, 0, oSun, { image_blend: c_white, radius: 800 }));
		create_celestial_shadows($"grandmom_{i}", [ "planet_mom", "moon_dad" ]);
		generate_solar_system_background_stars_vertex_buffer($"grandmom_{i}", 3000);
	}
	*/
	
	//temp_grandmom_solar_system[2] = instance_create_depth(0, 0, 0, oSun, { image_blend: c_red, radius: 60, orbit_speed: 0 });
	//temp_grandmom_solar_system[2] = instance_create_depth(0, 0, 0, oSun, { image_blend: c_red, radius: 60, orbit_size: 8000, orbit_speed: 0, orbit_angle: 270 });
	
	//temp_grandmom_solar_system[1] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(8, 0, 15), orbit_size: 400 } );
	
	//temp_grandmom_solar_system[0] = instance_create_depth(0, 0, 0, oSun, { image_blend: c_red, radius: 60, orbit_size: 1600, orbit_speed: 0, orbit_angle: 90 });
	//temp_grandmom_solar_system[1] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(8, 0, 15), orbit_size: 0, rotation_speed: 0 } );
	
	//temp_grandmom_solar_system[1] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(8, 0, 15), ocean_roughness: 0, orbit_size: 500 } );
	//temp_grandmom_solar_system[2] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(50, 50, 50), orbit_size: 300, orbit_speed: 2  } );
	//temp_grandmom_solar_system[3] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(50, 50, 50), orbit_size: 500, orbit_speed: -0.5 } );
	//temp_grandmom_solar_system[4] = instance_create_depth(0, 0, 0, oPlanet_Mom, { image_blend: make_color_rgb(50, 50, 50), orbit_size: 800, orbit_speed: -1 } );
	
	//
	for (var q = 0; q < array_length(CelestialSimulator.solar_systems_ids); q++)
	{
		//
		reset_solar_system_orbit_update_order(CelestialSimulator.solar_systems_ids[q]);
	}
	
	//
	load_solar_system("grandmom");
	
	camera_observing_instance = instance_find(oPlanet_Mom, 0);
}

// DEBUG
generate_default_solar_system();

// DEBUG DEBUG DEBUG
look_dir = 0;
look_pitch = 0;

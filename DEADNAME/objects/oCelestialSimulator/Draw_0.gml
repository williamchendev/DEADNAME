/// @description Celestial Rendering Event
// Render Behaviour for the Celestial Simulator - Draws the Celestial Objects given the Celestial Simulator's Properties

// Check if Celestial Simulator is Active
if (!active)
{
	// Inactive - Early Return
	return;
}

// Check if Solar System exists and is being viewed
if (solar_system_index == -1)
{
	// Not currently viewing a Solar System - Early Return
	return;
}

// Establish Solar System from Solar Systems Array
var temp_solar_system = solar_systems[solar_system_index];

// Check if any Celestial Objects within the Solar System are eligible to be Rendered
var temp_celestial_object_depth_render_count = array_length(solar_system_render_depth_sorting_index_array);

if (temp_celestial_object_depth_render_count == 0)
{
	// There are no Celestial Objects in the Solar System eligible to be Rendered - Early Return
	return;
}

// Iterate through Solar System's Depth Sorted Celestial Objects for Celestial Simulator Render Pass
var temp_celestial_object_depth_render_index = 0;

repeat (temp_celestial_object_depth_render_count)
{
	// Establish Celestial Object Instance at Index
	var temp_celestial_object_index = solar_system_render_depth_sorting_index_array[temp_celestial_object_depth_render_index];
	var temp_celestial_object_depth = solar_system_render_depth_sorting_depth_array[temp_celestial_object_index];
	var temp_celestial_object_instance = temp_solar_system[temp_celestial_object_index];
	
	// Compare Celestial Object's Type to determine Celestial Object's Render Behaviour
	switch (temp_celestial_object_instance.celestial_object_type)
	{
		case CelestialObjectType.Sun:
			#region Sun Rendering
			// Render Unlit Sun
			with (temp_celestial_object_instance)
			{
				// Set Default Blendmode
				gpu_set_blendmode(bm_normal);
				
				// Enable Z-Depth Rendering
				gpu_set_zwriteenable(true);
				gpu_set_ztestenable(true);
				
				// (Multiple Render Targets) Set Celestial Body Render, Diffuse & Emissive
				surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
				surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
				surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
				
				// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
				camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
				camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
				camera_apply(CelestialSimulator.camera_instance);
				
				// Set Celestial Object's Identity Matrix as Matrix World Identity
				matrix_set(matrix_world, identity_matrix);
				
				// Reset Celestial Body Depth Render Surface
				draw_clear_alpha(c_black, 0);
				draw_clear_depth(1);
				
				// Enable Sun Unlit Shader
				shader_set(shd_sun_unlit);
				
				// Set Sun Physical Properties
				shader_set_uniform_f(CelestialSimulator.sun_unlit_shader_radius_index, radius);
				shader_set_uniform_f(CelestialSimulator.sun_unlit_shader_elevation_index, elevation);
				shader_set_uniform_f(CelestialSimulator.sun_unlit_shader_position_index, x, y, z);
				shader_set_uniform_f(CelestialSimulator.sun_unlit_shader_euler_angles_index, euler_angle_x, euler_angle_y, euler_angle_z);
				
				// Draw Sun from Icosphere Vertex Buffer
				vertex_submit(icosphere_vertex_buffer, pr_trianglelist, diffuse_texture);
				
				// Reset Shader
				shader_reset();
				
				// Reset Surface Target
				surface_reset_target();
				
				// Disable Z-Depth Rendering
				gpu_set_zwriteenable(false);
				gpu_set_ztestenable(false);
				
				// Set Alpha Layering Blendmode - Correctly Layers Transparent Images over each other on Surfaces
				gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_src_alpha, bm_one);
				
				// (Multiple Render Targets) Set Post Processing, Diffuse, & Emissive Surfaces as Surface Targets
				surface_set_target_ext(0, CelestialSimulator.post_processing_surface);
				surface_set_target_ext(1, CelestialSimulator.diffuse_surface);
				surface_set_target_ext(2, CelestialSimulator.emissive_surface);
				
				// Enable Planet Render without Atmosphere Shader
				shader_set(shd_planet_no_atmosphere_lit);
				
				// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
				camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
				camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
				camera_apply(CelestialSimulator.camera_instance);
				
				// Set Sun Render Properties
				shader_set_uniform_f(CelestialSimulator.planet_no_atmosphere_lit_shader_planet_radius_index, render_depth_radius);
				shader_set_uniform_f(CelestialSimulator.planet_no_atmosphere_lit_shader_planet_position_index, x, y, z);
				
				// Set the Diffuse and Emissive Surfaces used for calculating the Post Processing Bloom Effect
				texture_set_stage(CelestialSimulator.planet_no_atmosphere_lit_shader_celestial_body_diffuse_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_diffuse_surface));
				texture_set_stage(CelestialSimulator.planet_no_atmosphere_lit_shader_celestial_body_emissive_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_emissive_surface));
				
				// Draw Final Sun Render with Atmosphere from Square UV Vertex Buffer
				vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, surface_get_texture(CelestialSimulator.celestial_body_render_surface));
				
				// Reset Shader
				shader_reset();
				
				// Reset Surface Target
				surface_reset_target();
			}
			#endregion
			break;
		case CelestialObjectType.Planet:
			#region Planet Rendering
			// Render Planet (Lithosphere, Hydrosphere, Atmosphere)
			with (temp_celestial_object_instance)
			{
				// Set Alpha Layering Blendmode - Correctly Layers Transparent Images over each other on Surfaces
				gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_src_alpha, bm_one);
				
				// Initialize Celestial Body's Lithosphere Surfaces
				if (!surface_exists(diffuse_texture_surface))
				{
				    diffuse_texture_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
				}
				
				if (!surface_exists(roughness_texture_surface))
				{
				    roughness_texture_surface = surface_create(texture_size * 2, texture_size, surface_r8unorm);
				}
				
				// (Multiple Render Targets) Set Celestial Body Diffuse Texture & Roughness Texture Surfaces as Surface Targets
				surface_set_target_ext(0, diffuse_texture_surface);
				surface_set_target_ext(1, roughness_texture_surface);
				
				// Reset Celestial Body Diffuse Texture & Roughness Texture Surfaces
				draw_clear(c_black);
				
				/*
				// Set Microclimate Sprite Render Shader
				shader_set(shd_planet_microclimate_sprite);
				
				// Iterate through all of the Celestial Body's Microclimates to generate the Celestial Body's Diffuse Texture & Roughness Texture Surfaces
				var temp_microclimate_index = 0;
				
				repeat (microclimate_count)
				{
					//
					//var temp_microclimate_color = make_color_hex(microclimate_color_hex_array[temp_microclimate_index]);
					
					//
					shader_set_uniform_f(CelestialSimulator.planet_microclimate_sprite_render_shader_diffuse_index, temp_microclimate_index / microclimate_count, 1, 1);
					shader_set_uniform_f(CelestialSimulator.planet_microclimate_sprite_render_shader_roughness_index, temp_microclimate_index / microclimate_count);
					
					// Draw Microclimate UV Vertex Buffer
					vertex_submit(microclimate_uv_vertex_buffer_array[temp_microclimate_index], pr_trianglelist, -1);
					
					// Increment Microclimate Index
					temp_microclimate_index++;
				}
				
				// Reset Shader
				shader_reset();
				*/
				
				//
				draw_sprite(sPlanet_PoliticalMap_Mom2, 0, 0, 0);
				
				// Set Planetary Decal Sprite Render Shader
				shader_set(shd_planet_decal_sprite);
				
				with (oCelestialCity)
				{
					//
					var temp_decal_sprite_index = sOverworld_City_GroundTexture;
					var temp_decal_image_index = 0;
					
					var temp_decal_image_xscale = 1;
					var temp_decal_image_yscale = 1;
					
					//
					shader_set_uniform_f(CelestialSimulator.planet_decal_sprite_render_shader_decal_position_index, sphere_vector_x, sphere_vector_y, sphere_vector_z);
					
					//
					shader_set_uniform_f_array(CelestialSimulator.planet_decal_sprite_render_shader_sprite_uvs_index, sprite_get_uvs(temp_decal_sprite_index, temp_decal_image_index));
					
					//
					var temp_decal_width = sprite_get_width(temp_decal_sprite_index);
					var temp_decal_height = sprite_get_height(temp_decal_sprite_index);
					
					var temp_decal_pivot_offset_x = sprite_get_xoffset(temp_decal_sprite_index);
					var temp_decal_pivot_offset_y = sprite_get_yoffset(temp_decal_sprite_index);
					
					var temp_decal_left = -temp_decal_pivot_offset_x * temp_decal_image_xscale;
					var temp_decal_top = -temp_decal_pivot_offset_y * temp_decal_image_yscale;
					var temp_decal_right = (temp_decal_width - temp_decal_pivot_offset_x) * temp_decal_image_xscale;
					var temp_decal_bottom = (temp_decal_height - temp_decal_pivot_offset_y) * temp_decal_image_yscale;
					
					//
					shader_set_uniform_f(CelestialSimulator.planet_decal_sprite_render_shader_sprite_horizontal_offset_index, temp_decal_left, temp_decal_right);
					shader_set_uniform_f(CelestialSimulator.planet_decal_sprite_render_shader_sprite_vertical_offset_index, temp_decal_top, temp_decal_bottom);
					
					//
					shader_set_uniform_f(CelestialSimulator.planet_decal_sprite_render_shader_surface_size_index, temp_celestial_object_instance.texture_size * 2, temp_celestial_object_instance.texture_size);
					
					//
					vertex_submit(CelestialSimulator.square_uv_3x_wrap_vertex_buffer, pr_trianglelist, sprite_get_texture(temp_decal_sprite_index, temp_decal_image_index));
				}
				
				// Reset Shader
				shader_reset();
				
				// Reset Surface Target
				surface_reset_target();
				
				// (Multiple Render Targets) Set Celestial Body Render, Diffuse, Emissive, & Atmospheric Depth Surfaces as Surface Targets
				surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
				surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
				surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
				surface_set_target_ext(3, CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
				
				// Reset Celestial Body Depth Render Surface
				draw_clear_alpha(c_black, 0);
				draw_clear_depth(1);
				
				// Reset Surface Target
				surface_reset_target();
				
				// Disable Z-Depth Rendering
				gpu_set_zwriteenable(false);
				gpu_set_ztestenable(false);
				
				// Render Celestial Object's Sub Object Back Layer
				if (sub_objects_render_enabled)
				{
					CelestialSimulator.render_celestial_object_sub_object_layer(temp_celestial_object_instance, false);
				}
				
				// Set Default Blendmode
				gpu_set_blendmode(bm_normal);
				
				// Enable Z-Depth Rendering
				gpu_set_zwriteenable(true);
				gpu_set_ztestenable(true);
				
				// (Multiple Render Targets) Set Celestial Body Render, Diffuse, Emissive, & Atmospheric Depth Surfaces as Surface Targets
				surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
				surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
				surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
				surface_set_target_ext(3, CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
				
				// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
				camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
				camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
				camera_apply(CelestialSimulator.camera_instance);
				
				// Set Celestial Object's Identity Matrix as Matrix World Identity
				matrix_set(matrix_world, identity_matrix);
				
				// Enable Planet Lithosphere Shader
				shader_set(shd_planet_lithosphere_lit);
				
				// Set Planet Lithosphere Shader Camera Properties
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_vsh_camera_position_index, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_fsh_camera_position_index, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
				
				// Set Planet Lithosphere Time Clock for Spatiotemporal Blue Noise
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_noise_time_index, CelestialSimulator.global_noise_time);
				
				// (Forward Rendered Lighting) Planet Lithosphere Light Source Shader Properties
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_exists_index, CelestialSimulator.light_source_exists);
				
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_position_x_index, CelestialSimulator.light_source_position_x);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_position_y_index, CelestialSimulator.light_source_position_y);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_position_z_index, CelestialSimulator.light_source_position_z);
				
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_color_r_index, CelestialSimulator.light_source_color_r);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_color_g_index, CelestialSimulator.light_source_color_g);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_color_b_index, CelestialSimulator.light_source_color_b);
				
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_radius_index, CelestialSimulator.light_source_radius);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_falloff_index, CelestialSimulator.light_source_falloff);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_intensity_index, CelestialSimulator.light_source_intensity);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_light_emitter_size_index, CelestialSimulator.light_source_emitter_size);
				
				// (Forward Rendered Lighting) Planet Lithosphere Sphere Soft Shadows Shader Properties
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_shadow_exists_index, sphere_shadow_exists);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_shadow_radius_index, sphere_shadow_radius);
				
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_shadow_position_x_index, sphere_shadow_position_x);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_shadow_position_y_index, sphere_shadow_position_y);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_shadow_position_z_index, sphere_shadow_position_z);
				
				// Set Planet Physical Properties
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_planet_radius_index, radius);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_vsh_planet_elevation_index, elevation);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_fsh_planet_elevation_index, elevation);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_planet_position_index, x, y, z);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_planet_euler_angles_index, euler_angle_x, euler_angle_y, euler_angle_z);
				
				// Set Planet Hydrosphere Properties
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_planet_ocean_elevation_index, ocean_elevation);
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_planet_ocean_foam_size_index, min(elevation * (1.0 - ocean_elevation), ocean_foam_size));
				
				// Set Planet Atmosphere Properties
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_atmosphere_radius_index, render_depth_radius);
				
				// Set Planet Emissive Properties
				shader_set_uniform_f(CelestialSimulator.planet_lithosphere_lit_shader_emissive_index, surface_emissive);
				
				// Set Planet Ocean Caustics Properties
				texture_set_stage(CelestialSimulator.planet_lithosphere_lit_shader_ocean_caustics_texture_index, CelestialSimulator.ocean_caustics_texture);
				shader_set_uniform_f_array(CelestialSimulator.planet_lithosphere_lit_shader_ocean_caustics_uvs_index, CelestialSimulator.ocean_caustics_animation_uvs[ocean_caustics_animation_index]);
				
				// Set Planet Texture Data
				texture_set_stage(CelestialSimulator.planet_lithosphere_lit_shader_planet_texture_index, surface_get_texture(roughness_texture_surface));
				
				// Draw Planet Lithosphere from Icosphere Vertex Buffer
				vertex_submit(icosphere_vertex_buffer, pr_trianglelist, surface_get_texture(diffuse_texture_surface));
				
				// Reset Shader
				shader_reset();
				
				// Set Alpha Layering Blendmode - Correctly Layers Transparent Images over each other on Surfaces
				gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_src_alpha, bm_one);
				
				// Check if Planet's Ocean is Enabled and should be Rendered
				if (ocean)
				{
					// Reset Surface Target
					surface_reset_target();
					
					// Reset Camera Orientation
					camera_set_view_mat(GameManager.camera_instance, GameManager.view_matrix);
					camera_set_proj_mat(GameManager.camera_instance, GameManager.projection_matrix);
					camera_apply(GameManager.camera_instance);
					
					// Reset Matrix World Identity
					matrix_set(matrix_world, GameManager.identity_matrix);
					
					// Copy Celestial Body's Atmosphere Depth Mask Surface to Hydrosphere's Atmosphere Depth Mask Surface
					surface_copy(CelestialSimulator.hydrosphere_atmosphere_depth_mask_surface, 0, 0, CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
					
					// Initialize Celestial Body's Hydrosphere Surfaces
					if (!surface_exists(hydrosphere_displacement_map_surface))
					{
						hydrosphere_displacement_map_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					if (!surface_exists(hydrosphere_jacobian_foam_map_surface))
					{
						hydrosphere_jacobian_foam_map_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					if (!surface_exists(hydrosphere_blurred_foam_surface))
					{
						hydrosphere_blurred_foam_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					if (!surface_exists(hydrosphere_ping_pong_foam_a_surface))
					{
						hydrosphere_ping_pong_foam_a_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					if (!surface_exists(hydrosphere_ping_pong_foam_b_surface))
					{
						hydrosphere_ping_pong_foam_b_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					if (!surface_exists(hydrosphere_final_foam_surface))
					{
						hydrosphere_final_foam_surface = surface_create(texture_size * 2, texture_size, surface_rgba8unorm);
					}
					
					// Set Hydrosphere Displacement Map Surface as Surface Target
					surface_set_target(hydrosphere_displacement_map_surface);
					
					// Enable Celestial Hydrosphere Displacement Map Rendering Shader
					shader_set(shd_celestial_hydrosphere_displacement_render);
					
					// Set Texture Size Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_texture_size_index, texture_size * 2, texture_size);
					
					// Set Displacement Time Clock for Gerstner Wave's Temporal Calculation
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_time_index, CelestialSimulator.global_hydrosphere_time * ocean_wave_displacement_time_multiplier);
					
					// Set Planet Hydrosphere Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_hydrosphere_radius_index, radius + elevation * ocean_elevation);
					
					shader_set_uniform_i(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_count_index, ocean_waves_count);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_noise_length_index, ocean_wave_noise_length);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_noise_intensity_index, ocean_wave_noise_intensity);
					shader_set_uniform_f_array(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_origin_index, ocean_wave_origin_array);
					shader_set_uniform_f_array(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_amplitude_index, ocean_wave_amplitude_array);
					shader_set_uniform_f_array(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_frequency_index, ocean_wave_frequency_array);
					shader_set_uniform_f_array(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_phase_index, ocean_wave_phase_array);
					shader_set_uniform_f_array(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_wave_steepness_index, ocean_wave_steepness_array);
					
					// Set Polar Fade Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_pole_fade_e0_index, ocean_wave_polar_fade_e0);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_displacement_map_render_shader_pole_fade_e1_index, ocean_wave_polar_fade_e1);
					
					// Draw Hydrosphere Displacement Map Render from Square UV Vertex Buffer
					vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, -1);
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
					
					// Set Hydrosphere Jacobian Foam Map Surface as Surface Target
					surface_set_target(hydrosphere_jacobian_foam_map_surface);
					
					// Enable Celestial Hydrosphere Jacobian Foam Shader
					shader_set(shd_celestial_hydrosphere_jacobian_foam);
					
					// Set Texture Size Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_texture_size_index, texture_size * 2, texture_size);
					
					// Set Planet Hydrosphere Foam Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_a_min_index, ocean_foam_a_minimum);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_a_max_index, ocean_foam_a_maximum);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_a_sample_offset_index, ocean_foam_a_sample_offset);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_a_max_displacement_index, ocean_foam_a_maximum_displacement);
					
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_b_min_index, ocean_foam_b_minimum);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_b_max_index, ocean_foam_b_maximum);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_b_sample_offset_index, ocean_foam_b_sample_offset);
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_jacobian_foam_shader_foam_b_max_displacement_index, ocean_foam_b_maximum_displacement);
					
					// Draw Hydrosphere "Raw" Jacobian Foam from Square UV Vertex Buffer using the Hydrosphere Displacement Map for the Shader Calculation
					vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, surface_get_texture(hydrosphere_displacement_map_surface));
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
					
					// Set Hydrosphere Blurred Foam Surface as Surface Target
					surface_set_target(hydrosphere_blurred_foam_surface);
					
					// Enable (Wrapped) Horizontal Blur Shader
					shader_set(shd_blur_horizontal_wrap);
					
					// Set Horizontal Blur Properties
					shader_set_uniform_f(CelestialSimulator.blur_horizontal_wrapped_shader_blur_width_index, ocean_foam_blur_size);
					shader_set_uniform_f(CelestialSimulator.blur_horizontal_wrapped_shader_texel_width_index, 1.0 / (texture_size * 2));
					
					// Draw Hydrosphere Foam Map for Blur Effect's First Pass (Horizontal)
					draw_surface_ext(hydrosphere_jacobian_foam_map_surface, 0, 0, 1, 1, 0, c_white, 1);
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
					
					// Set (Alternating) Ping Pong Hydrosphere Foam Surface as Surface Target
					surface_set_target(hydrosphere_foam_ping_pong ? hydrosphere_ping_pong_foam_a_surface : hydrosphere_ping_pong_foam_b_surface);
					
					// Enable Vertical Blur Shader
					shader_set(shd_blur_vertical);
					
					// Blur Vertical Shader Indexes
					shader_set_uniform_f(CelestialSimulator.blur_vertical_shader_blur_height_index, ocean_foam_blur_size);
					shader_set_uniform_f(CelestialSimulator.blur_vertical_shader_texel_height_index, 1.0 / texture_size);
					
					// Draw Hydrosphere Foam Map for Blur Effect's Second Pass (Vertical)
					draw_surface_ext(hydrosphere_blurred_foam_surface, 0, 0, 1, 1, 0, c_white, 1);
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
					
					// Set Hydrosphere Final Foam Surface as Surface Target
					surface_set_target(hydrosphere_final_foam_surface);
					
					// Enable Celestial Hydrosphere Final Foam Shader
					shader_set(shd_celestial_hydrosphere_final_foam);
					
					// Set Texture Size Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_final_foam_shader_texture_size_index, texture_size * 2, texture_size);
					
					// Set Temporal Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_final_foam_shader_delta_time_index, CelestialSimulator.global_clock_delta_time);
					
					// Set Foam Decay Properties
					shader_set_uniform_f(CelestialSimulator.celestial_hydrosphere_final_foam_shader_foam_decay_index, -3.5);
					
					// Set Foam Map Properites
					texture_set_stage(CelestialSimulator.celestial_hydrosphere_final_foam_shader_ocean_foam_history_index, surface_get_texture(hydrosphere_foam_ping_pong ? hydrosphere_ping_pong_foam_b_surface : hydrosphere_ping_pong_foam_a_surface));
					texture_set_stage(CelestialSimulator.celestial_hydrosphere_final_foam_shader_ocean_foam_current_index, surface_get_texture(hydrosphere_foam_ping_pong ? hydrosphere_ping_pong_foam_a_surface : hydrosphere_ping_pong_foam_b_surface));
					
					// Draw Hydrosphere Final Foam from Square UV Vertex Buffer
					vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, -1);
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
					
					// Copy Hydrosphere Finalized Foam Surface to Foam's Alternating Ping Pong Surface
					surface_copy(hydrosphere_foam_ping_pong ? hydrosphere_ping_pong_foam_b_surface : hydrosphere_ping_pong_foam_a_surface, 0, 0, hydrosphere_final_foam_surface);
					
					// Alternate Hydrosphere Foam's Ping Pong Boolean
					hydrosphere_foam_ping_pong = !hydrosphere_foam_ping_pong;
					
					// (Multiple Render Targets) Set Celestial Body Render, Diffuse, Emissive, & Atmospheric Depth Surfaces as Surface Targets
					surface_set_target_ext(0, CelestialSimulator.celestial_body_render_surface);
					surface_set_target_ext(1, CelestialSimulator.celestial_body_diffuse_surface);
					surface_set_target_ext(2, CelestialSimulator.celestial_body_emissive_surface);
					surface_set_target_ext(3, CelestialSimulator.celestial_body_atmosphere_depth_mask_surface);
					
					// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
					camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
					camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
					camera_apply(CelestialSimulator.camera_instance);
					
					// Set Celestial Object's Identity Matrix as Matrix World Identity
					matrix_set(matrix_world, identity_matrix);
					
					// Enable Planet Hydrosphere Shader
					shader_set(shd_planet_hydrosphere_lit);
					
					// Set Planet Hydrosphere Shader Camera Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_vsh_camera_position_index, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_fsh_camera_position_index, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
					
					// Set Planet Hydrosphere Time Clock for Spatiotemporal Blue Noise
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_noise_time_index, CelestialSimulator.global_noise_time);
					
					// Set Planet Hydrosphere World Matrix Shader Properties
					shader_set_uniform_matrix_array(CelestialSimulator.planet_hydrosphere_lit_shader_world_matrix_index, identity_matrix);
					
					// Set Planet Hydrosphere Lighting Render Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_specular_intensity_index, CelestialSimulator.global_hydrosphere_specular_intensity);
					
					// (Forward Rendered Lighting) Planet Hydrosphere Light Source Shader Properties
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_exists_index, CelestialSimulator.light_source_exists);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_position_x_index, CelestialSimulator.light_source_position_x);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_position_y_index, CelestialSimulator.light_source_position_y);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_position_z_index, CelestialSimulator.light_source_position_z);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_color_r_index, CelestialSimulator.light_source_color_r);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_color_g_index, CelestialSimulator.light_source_color_g);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_color_b_index, CelestialSimulator.light_source_color_b);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_radius_index, CelestialSimulator.light_source_radius);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_falloff_index, CelestialSimulator.light_source_falloff);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_intensity_index, CelestialSimulator.light_source_intensity);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_light_emitter_size_index, CelestialSimulator.light_source_emitter_size);
					
					// (Forward Rendered Lighting) Planet Hydrosphere Sphere Soft Shadows Shader Properties
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_shadow_exists_index, sphere_shadow_exists);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_shadow_radius_index, sphere_shadow_radius);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_shadow_position_x_index, sphere_shadow_position_x);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_shadow_position_y_index, sphere_shadow_position_y);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_shadow_position_z_index, sphere_shadow_position_z);
					
					// Set Planet Physical Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_radius_index, radius);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_vsh_planet_elevation_index, elevation);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_fsh_planet_elevation_index, elevation);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_position_index, x, y, z);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_euler_angles_index, euler_angle_x, euler_angle_y, euler_angle_z);
					
					// Set Planet Hydrosphere Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_vsh_time_index, CelestialSimulator.global_hydrosphere_time * ocean_wave_displacement_time_multiplier);
					
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_radius_index, radius + elevation * ocean_elevation);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_elevation_index, ocean_elevation);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_displacement_multiplier_index, ocean_wave_displacement_multiplier);
					
					shader_set_uniform_i(CelestialSimulator.planet_hydrosphere_lit_shader_wave_count_index, ocean_waves_count);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_wave_noise_length_index, ocean_wave_noise_length);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_wave_noise_intensity_index, ocean_wave_noise_intensity);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_wave_origin_index, ocean_wave_origin_array);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_wave_amplitude_index, ocean_wave_amplitude_array);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_wave_frequency_index, ocean_wave_frequency_array);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_wave_phase_index, ocean_wave_phase_array);
					shader_set_uniform_f_array(CelestialSimulator.planet_hydrosphere_lit_shader_wave_steepness_index, ocean_wave_steepness_array);
					
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_pole_fade_e0_index, ocean_wave_polar_fade_e0);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_pole_fade_e1_index, ocean_wave_polar_fade_e1);
					
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_fsh_planet_ocean_elevation_index, ocean_elevation);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_roughness_index, ocean_roughness);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_color_index, color_get_red(ocean_color) / 255, color_get_green(ocean_color) / 255, color_get_blue(ocean_color) / 255, ocean_alpha);
					
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_fsh_time_index, CelestialSimulator.global_hydrosphere_time);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_planet_ocean_rotation_speed_index, ocean_rotation_speed);
					
					// Set Planet Hydrosphere Foam Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_size_index, min(elevation * (1.0 - ocean_elevation), ocean_foam_size));
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_color_a_index, color_get_red(ocean_foam_min_color) / 255, color_get_green(ocean_foam_min_color) / 255, color_get_blue(ocean_foam_min_color) / 255, ocean_foam_min_alpha);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_color_b_index, color_get_red(ocean_foam_max_color) / 255, color_get_green(ocean_foam_max_color) / 255, color_get_blue(ocean_foam_max_color) / 255, ocean_foam_max_alpha);
					
					texture_set_stage(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_map_index, surface_get_texture(hydrosphere_final_foam_surface));
					texture_set_stage(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_texture_index, sprite_get_texture(sCelestial_Ocean_FoamMap, 0));
					texture_set_stage(CelestialSimulator.planet_hydrosphere_lit_shader_ocean_foam_edges_texture_index, sprite_get_texture(sCelestial_Ocean_FoamEdgesMap, 0));
					
					// Set Planet Emissive Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_emissive_index, ocean_emissive);
					
					// Set Celestial Simulator Screen Space Surface Properties
					texture_set_stage(CelestialSimulator.planet_hydrosphere_lit_shader_depth_surface_index, surface_get_texture(CelestialSimulator.hydrosphere_atmosphere_depth_mask_surface));
					
					// Set Planet Atmosphere Properties
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_vsh_atmosphere_radius_index, render_depth_radius);
					shader_set_uniform_f(CelestialSimulator.planet_hydrosphere_lit_shader_fsh_atmosphere_radius_index, render_depth_radius);
					
					// Draw Planet Hydrosphere from Icosphere Vertex Buffer
					vertex_submit(icosphere_vertex_buffer, pr_trianglelist, sprite_get_texture(sCelestial_Ocean_NormalMap, 0));
					
					// Reset Shader
					shader_reset();
				}
				
				// Reset Surface Target
				surface_reset_target();
				
				// Disable Z-Depth Rendering
				gpu_set_zwriteenable(false);
				gpu_set_ztestenable(false);
				
				// Check if Celestial Object's Sub Object Rendering is Enabled
				if (sub_objects_render_enabled)
				{
					// Reset Draw Color & Transparency
					draw_set_color(c_white);
					draw_set_alpha(1);
					
					// Battle Unit Connections UI Behaviour
					if (battle_unit_connection_entries > 0)
					{
						// Render Battle Unit Connections over Celestial Object
						CelestialSimulator.render_celestial_battle_unit_connections_ui(temp_celestial_object_instance);
					}
					
					// Check if Celestial Object is the Celestial Simulator's Observed Instance and Celestial Simulator Observation UI should be Rendered
					if (temp_celestial_object_instance == CelestialSimulator.camera_observing_instance)
					{
						// Selected Unit Movement Path UI Behaviour
						if (CelestialSimulator.selected_unit_movement_path_ui)
						{
							// Render Selected Unit's Pathfinding Movement over Celestial Object
							CelestialSimulator.render_selected_unit_movement_path_ui();
						}
					}
					
					// Render Celestial Object's Sub Object Front Layer
					CelestialSimulator.render_celestial_object_sub_object_layer(temp_celestial_object_instance, true);
				}
				
				// Check if Planet's Atmosphere is Enabled and should be Rendered
				if (sky)
				{
					// Set Clouds Depth Render Surface as Surface Target
					surface_set_target(CelestialSimulator.clouds_render_surface);
					
					// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
					camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
					camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
					camera_apply(CelestialSimulator.camera_instance);
					
					// Set Celestial Object's Identity Matrix as Matrix World Identity
					matrix_set(matrix_world, identity_matrix);
					
					// Reset Clouds Depth Render Surface
					draw_clear_alpha(c_black, 0);
					
					// Check if Planet's Atmosphere will contain Clouds
					if (clouds)
					{
						// Enable SDF Sphere Volumetric Cloud Lit Shader for Rendering Planet's Clouds within Atmosphere
						shader_set(shd_sdf_sphere_volumetric_cloud_lit);
						
						// Set Atmosphere Cloud Rendering Shader Camera Properties
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_camera_position, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
						
						// Set Atmosphere Cloud Noise Texture Sampling Properties
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_noise_square_size_index, 2048);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_noise_cube_size_index, 256);
						
						// Set Atmosphere Global Cloud Lighting and Rendering Properties
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_scatter_point_samples_count_index, CelestialSimulator.global_clouds_scatter_point_samples_count);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_depth_samples_count_index, CelestialSimulator.global_clouds_light_depth_samples_count);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_sample_scale_index, CelestialSimulator.global_clouds_sample_scale);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_density_falloff_index, CelestialSimulator.global_clouds_density_falloff);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_anisotropic_light_scattering_index, CelestialSimulator.global_clouds_anisotropic_light_scattering_strength);
						
						// (Forward Rendered Lighting) Atmosphere Cloud Light Source Shader Properties
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_exists_index, CelestialSimulator.light_source_exists);
						
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_position_x_index, CelestialSimulator.light_source_position_x);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_position_y_index, CelestialSimulator.light_source_position_y);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_position_z_index, CelestialSimulator.light_source_position_z);
						
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_color_r_index, CelestialSimulator.light_source_color_r);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_color_g_index, CelestialSimulator.light_source_color_g);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_color_b_index, CelestialSimulator.light_source_color_b);
						
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_radius_index, CelestialSimulator.light_source_radius);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_falloff_index, CelestialSimulator.light_source_falloff);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_intensity_index, CelestialSimulator.light_source_intensity);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_light_emitter_size_index, CelestialSimulator.light_source_emitter_size);
						
						// (Forward Rendered Lighting) Atmosphere Cloud Sphere Soft Shadows Shader Properties
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_shadow_exists_index, sphere_shadow_exists);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_shadow_radius_index, sphere_shadow_radius);
						
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_shadow_position_x_index, sphere_shadow_position_x);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_shadow_position_y_index, sphere_shadow_position_y);
						shader_set_uniform_f_array(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_shadow_position_z_index, sphere_shadow_position_z);
						
						// Set Planet Atmosphere Properties
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_atmosphere_radius_index, render_depth_radius);
						
						// Set Planet Physical Properties
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_vsh_planet_radius_index, radius);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_fsh_planet_radius_index, radius);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_vsh_planet_position_index, x, y, z);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_fsh_planet_position_index, x, y, z);
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_planet_euler_angles_index, euler_angle_x, euler_angle_y, euler_angle_z);
						
						// Set Cloud Color
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_color_index, color_get_red(clouds_color) / 255, color_get_green(clouds_color) / 255, color_get_blue(clouds_color) / 255);
						
						// Set Cloud Ambient Light Color
						var temp_cloud_ambient_light_color_red = (color_get_red(image_blend) / 255) * (color_get_red(clouds_ambient_color) / 255);
						var temp_cloud_ambient_light_color_green = (color_get_green(image_blend) / 255) * (color_get_green(clouds_ambient_color) / 255);
						var temp_cloud_ambient_light_color_blue = (color_get_blue(image_blend) / 255) * (color_get_blue(clouds_ambient_color) / 255);
						
						shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_ambient_light_color_index, temp_cloud_ambient_light_color_red, temp_cloud_ambient_light_color_green, temp_cloud_ambient_light_color_blue);
						
						// Set the Atmosphere Mask Texture of the Planet's Depth Render
						texture_set_stage(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_planet_depth_mask_texture_index, surface_get_texture(CelestialSimulator.celestial_body_atmosphere_depth_mask_surface));
						
						// Iterate through all Clouds in Planet's Atmosphere
						var temp_cloud_index = 0;
						var temp_cloud_count = array_length(temp_celestial_object_instance.clouds_index_array);
						
						repeat (temp_cloud_count)
						{
							// Find Cloud's Sorted Index
							var temp_cloud_sorted_index = temp_celestial_object_instance.clouds_index_array[temp_cloud_index];
							
							// Find Individual Cloud Render Properties from Planet Cloud Depth Sorted Render Property DS Lists
							var temp_cloud_u = ds_list_find_value(temp_celestial_object_instance.clouds_render_u_list, temp_cloud_sorted_index);
							var temp_cloud_v = ds_list_find_value(temp_celestial_object_instance.clouds_render_v_list, temp_cloud_sorted_index);
							var temp_cloud_height = ds_list_find_value(temp_celestial_object_instance.clouds_render_height_list, temp_cloud_sorted_index);
							var temp_cloud_radius = ds_list_find_value(temp_celestial_object_instance.clouds_render_radius_list, temp_cloud_sorted_index);
							var temp_cloud_density = ds_list_find_value(temp_celestial_object_instance.clouds_render_density_list, temp_cloud_sorted_index);
							var temp_cloud_absorption = ds_list_find_value(temp_celestial_object_instance.clouds_render_absorption_list, temp_cloud_sorted_index);
							
							// Set Atmosphere Time Clock for Spatiotemporal Blue Noise
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_noise_time_index, CelestialSimulator.global_noise_time + temp_cloud_sorted_index * CelestialSimulator.global_clouds_temporal_blue_noise_offset);
							
							// Set Cloud Render Properties
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_vsh_cloud_radius_index, temp_cloud_radius);
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_fsh_cloud_radius_index, temp_cloud_radius);
							
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_uv_index, temp_cloud_u, temp_cloud_v);
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_height_index, temp_cloud_height);
							
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_density_index, CelestialSimulator.global_clouds_density * temp_cloud_density);
							shader_set_uniform_f(CelestialSimulator.sdf_sphere_volumetric_clouds_lit_shader_cloud_absorption_index, CelestialSimulator.global_clouds_absorption * temp_cloud_absorption);
							
							// Draw SDF Sphere Volumetric Cloud from Square UV Vertex Buffer
							vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, CelestialSimulator.cloud_noise_texture);
							
							// Increment Cloud Index
							temp_cloud_index++;
						}
						
						// Reset Shader
						shader_reset();
					}
					
					// Reset Surface Target
					surface_reset_target();
					
					// (Multiple Render Targets) Set Post Processing, Diffuse, & Emissive Surfaces as Surface Targets
					surface_set_target_ext(0, CelestialSimulator.post_processing_surface);
					surface_set_target_ext(1, CelestialSimulator.diffuse_surface);
					surface_set_target_ext(2, CelestialSimulator.emissive_surface);
					
					// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
					camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
					camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
					camera_apply(CelestialSimulator.camera_instance);
					
					// Set Celestial Object's Identity Matrix as Matrix World Identity
					matrix_set(matrix_world, identity_matrix);
					
					// Enable Planet Atmosphere Shader
					shader_set(shd_planet_atmosphere_lit);
					
					// Set Planet Atmosphere Shader Camera Properties
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_camera_position_index, CelestialSimulator.camera_position_x, CelestialSimulator.camera_position_y, CelestialSimulator.camera_position_z);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_camera_dimensions_index, GameManager.game_width, GameManager.game_height);
					
					// Set Atmosphere Time Clock for Spatiotemporal Blue Noise
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_noise_time_index, CelestialSimulator.global_noise_time);
					
					// Set Planet Atmosphere Sampling Properties
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_scatter_point_samples_num_index, CelestialSimulator.global_atmosphere_scatter_point_samples_count);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_optical_depth_samples_num_index, CelestialSimulator.global_atmosphere_optical_depth_samples_count);
					
					// (Forward Rendered Lighting) Planet Atmosphere Light Source Shader Properties
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_exists_index, CelestialSimulator.light_source_exists);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_position_x_index, CelestialSimulator.light_source_position_x);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_position_y_index, CelestialSimulator.light_source_position_y);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_position_z_index, CelestialSimulator.light_source_position_z);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_radius_index, CelestialSimulator.light_source_radius);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_falloff_index, CelestialSimulator.light_source_falloff);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_intensity_index, CelestialSimulator.light_source_intensity);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_light_emitter_size_index, CelestialSimulator.light_source_emitter_size);
					
					// (Forward Rendered Lighting) Planet Atmosphere Sphere Soft Shadows Shader Properties
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_shadow_exists_index, sphere_shadow_exists);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_shadow_radius_index, sphere_shadow_radius);
					
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_shadow_position_x_index, sphere_shadow_position_x);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_shadow_position_y_index, sphere_shadow_position_y);
					shader_set_uniform_f_array(CelestialSimulator.planet_atmosphere_lit_shader_shadow_position_z_index, sphere_shadow_position_z);
					
					// Set Planet Atmosphere Cloud Properties
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_clouds_alpha_blending_power_index, CelestialSimulator.global_clouds_alpha_blending_power);
					
					// Set Atmosphere Render Properties
					var temp_planet_atmosphere_scatter_r = power(400 / sky_light_wavelength_r, 4) * sky_light_scattering_strength;
					var temp_planet_atmosphere_scatter_g = power(400 / sky_light_wavelength_g, 4) * sky_light_scattering_strength;
					var temp_planet_atmosphere_scatter_b = power(400 / sky_light_wavelength_b, 4) * sky_light_scattering_strength;
					
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_vsh_atmosphere_radius_index, render_depth_radius);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_fsh_atmosphere_radius_index, render_depth_radius);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_atmosphere_density_falloff_index, sky_density_falloff);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_atmosphere_scattering_coefficients_index, temp_planet_atmosphere_scatter_r, temp_planet_atmosphere_scatter_g, temp_planet_atmosphere_scatter_b);
					
					// Set Planet Render Properties
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_planet_radius_index, radius);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_vsh_planet_position_index, x, y, z);
					shader_set_uniform_f(CelestialSimulator.planet_atmosphere_lit_shader_fsh_planet_position_index, x, y, z);
					
					// Set the Atmosphere Mask Texture of the Planet's Depth Render
					texture_set_stage(CelestialSimulator.planet_atmosphere_lit_shader_clouds_surface_texture_index, surface_get_texture(CelestialSimulator.clouds_render_surface));
					texture_set_stage(CelestialSimulator.planet_atmosphere_lit_shader_planet_depth_mask_texture_index, surface_get_texture(CelestialSimulator.celestial_body_atmosphere_depth_mask_surface));
					
					// Set the Diffuse and Emissive Surfaces used for calculating the Post Processing Bloom Effect
					texture_set_stage(CelestialSimulator.planet_atmosphere_lit_shader_celestial_body_diffuse_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_diffuse_surface));
					texture_set_stage(CelestialSimulator.planet_atmosphere_lit_shader_celestial_body_emissive_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_emissive_surface));
					
					// Draw Final Planet Render with Atmosphere from Square UV Vertex Buffer
					vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, surface_get_texture(CelestialSimulator.celestial_body_render_surface));
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
				}
				else
				{
					// (Multiple Render Targets) Set Post Processing, Diffuse, & Emissive Surfaces as Surface Targets
					surface_set_target_ext(0, CelestialSimulator.post_processing_surface);
					surface_set_target_ext(1, CelestialSimulator.diffuse_surface);
					surface_set_target_ext(2, CelestialSimulator.emissive_surface);
					
					// Enable Planet Render without Atmosphere Shader
					shader_set(shd_planet_no_atmosphere_lit);
					
					// Set Celestial Simulator's Perspective View Matrix, Projection Matrix, and Camera Active for current Surface Render
					camera_set_view_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_view_matrix);
					camera_set_proj_mat(CelestialSimulator.camera_instance, CelestialSimulator.camera_projection_matrix);
					camera_apply(CelestialSimulator.camera_instance);
					
					// Set Planet Render Properties
					shader_set_uniform_f(CelestialSimulator.planet_no_atmosphere_lit_shader_planet_radius_index, render_depth_radius);
					shader_set_uniform_f(CelestialSimulator.planet_no_atmosphere_lit_shader_planet_position_index, x, y, z);
					
					// Set the Diffuse and Emissive Surfaces used for calculating the Post Processing Bloom Effect
					texture_set_stage(CelestialSimulator.planet_no_atmosphere_lit_shader_celestial_body_diffuse_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_diffuse_surface));
					texture_set_stage(CelestialSimulator.planet_no_atmosphere_lit_shader_celestial_body_emissive_surface_texture_index, surface_get_texture(CelestialSimulator.celestial_body_emissive_surface));
					
					// Draw Final Planet Render with Atmosphere from Square UV Vertex Buffer
					vertex_submit(CelestialSimulator.square_uv_vertex_buffer, pr_trianglelist, surface_get_texture(CelestialSimulator.celestial_body_render_surface));
					
					// Reset Shader
					shader_reset();
					
					// Reset Surface Target
					surface_reset_target();
				}
			}
			#endregion
			break;
		default:
			// Celestial Object is not a Planet - Skip rendering Lithosphere
			break;
	}
	
	// Increment Celestial Object Index
	temp_celestial_object_depth_render_index++;
}

// Reset Camera Orientation
camera_set_view_mat(GameManager.camera_instance, GameManager.view_matrix);
camera_set_proj_mat(GameManager.camera_instance, GameManager.projection_matrix);
camera_apply(GameManager.camera_instance);

// Reset Matrix World Identity
matrix_set(matrix_world, GameManager.identity_matrix);

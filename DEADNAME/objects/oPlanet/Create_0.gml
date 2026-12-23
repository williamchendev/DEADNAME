/// @description Default Planet Initialization
// Initializes the Celestial for Planet Simulator Behaviour and Rendering

// Initialize Celestial Body's Geodesic Icosphere
event_inherited();

// Update Celestial Object Type to Planet
celestial_object_type = CelestialObjectType.Planet;

// Initialize Empty Sphere Soft Shadow Settings
sphere_shadow_instance = array_create(CelestialSimMaxShadows, noone);

sphere_shadow_exists = array_create(CelestialSimMaxShadows);
sphere_shadow_radius = array_create(CelestialSimMaxShadows);

sphere_shadow_position_x = array_create(CelestialSimMaxShadows);
sphere_shadow_position_y = array_create(CelestialSimMaxShadows);
sphere_shadow_position_z = array_create(CelestialSimMaxShadows);

// Initialize Empty Ocean Wave Settings
ocean_wave_direction_array = array_create(CelestialSimMaxHydrosphereWaves * 2);
ocean_wave_steepness_array = array_create(CelestialSimMaxHydrosphereWaves);
ocean_wave_length_array = array_create(CelestialSimMaxHydrosphereWaves);
ocean_wave_speed_array = array_create(CelestialSimMaxHydrosphereWaves);

// Initialize Default Ocean Wave Settings
ocean_wave_direction_array[0] =		1;
ocean_wave_direction_array[1] =		0;
ocean_wave_steepness_array[0] =		0.6;
ocean_wave_length_array[0] =		0.1;
ocean_wave_speed_array[0] = 		1.0;

ocean_wave_direction_array[2] = 	0.5;
ocean_wave_direction_array[3] = 	-0.5;
ocean_wave_steepness_array[1] = 	1.2;
ocean_wave_length_array[1] =		0.5;
ocean_wave_speed_array[1] = 		1.2;

ocean_wave_direction_array[4] = 	0.1;
ocean_wave_direction_array[5] = 	0.9;
ocean_wave_steepness_array[2] = 	0.7;
ocean_wave_length_array[2] =		0.1;
ocean_wave_speed_array[2] = 		0.8;

ocean_wave_direction_array[6] = 	-0.3;
ocean_wave_direction_array[7] = 	0.7;
ocean_wave_steepness_array[3] = 	1.2;
ocean_wave_length_array[3] =		0.3;
ocean_wave_speed_array[3] = 		1.5;

// Initialize Empty Ocean Wave Settings
ocean_waves_count = 0;
ocean_wave_origin_array = array_create(0);
ocean_wave_amplitude_array = array_create(0);
ocean_wave_frequency_array = array_create(0);
ocean_wave_phase_array = array_create(0);
ocean_wave_steepnesss_array = array_create(0);

ocean_wave_noise_length = 4;

ocean_wave_polar_fade_e0 = 0.001;
ocean_wave_polar_fade_e1 = 0.2;

//
ocean_wave_init = function(origin_x, origin_y, origin_z, amplitude, frequency, phase, steepness)
{
	//
	ocean_wave_origin_array[ocean_waves_count * 3 + 0] = origin_x;
	ocean_wave_origin_array[ocean_waves_count * 3 + 1] = origin_y;
	ocean_wave_origin_array[ocean_waves_count * 3 + 2] = origin_z;
	
	//
	ocean_wave_amplitude_array[ocean_waves_count] = amplitude;
	
	//
	ocean_wave_frequency_array[ocean_waves_count] = frequency;
	
	//
	ocean_wave_phase_array[ocean_waves_count] = phase;
	
	//
	ocean_wave_steepnesss_array[ocean_waves_count] = steepness;
	
	//
	ocean_waves_count++;
}

//
ocean_wave_init(  0.50306,   0.56250,   0.65615,  0.4855,  0.0571,  0.7337,  0.55);
ocean_wave_init( -0.33528,  -0.81250,   0.47690,  0.3748,  0.0827,  0.7844,  0.60);
ocean_wave_init( -0.46001,   0.06250,  -0.88571,  0.2951,  0.1164,  0.9372,  0.65);
ocean_wave_init( -0.90795,  -0.18750,   0.37479,  0.2307,  0.1653,  1.2448,  0.70);
ocean_wave_init(  0.70925,  -0.68750,  -0.15593,  0.1816,  0.2327,  1.6591,  0.70);
ocean_wave_init(  0.26912,  -0.43750,   0.85800,  0.1472,  0.3142,  1.5574,  0.75);
ocean_wave_init( -0.88547,   0.43750,  -0.15663,  0.1204,  0.4189,  1.8588,  0.75);
ocean_wave_init(  0.80150,   0.31250,  -0.50985,  0.0999,  0.5464,  2.4036,  0.75);
ocean_wave_init( -0.71535,  -0.56250,  -0.41456,  0.0842,  0.6981,  2.9685,  0.75);
ocean_wave_init(  0.93748,  -0.06250,   0.34237,  0.0720,  0.8727,  2.9936,  0.80);
ocean_wave_init( -0.42986,   0.81250,   0.39378,  0.0634,  1.0472,  3.1058,  0.80);
ocean_wave_init(  0.34799,   0.93750,   0.00000,  0.0573,  1.2083,  3.9348,  0.80);
ocean_wave_init( -0.04472,  -0.93750,  -0.34510,  0.0526,  1.3659,  3.1626,  0.80);
ocean_wave_init( -0.25500,   0.18750,   0.94859,  0.0494,  1.4960,  4.2429,  0.80);
ocean_wave_init(  0.06349,   0.68750,  -0.72340,  0.0469,  1.6111,  3.7246,  0.80);
ocean_wave_init(  0.40262,  -0.31250,  -0.86037,  0.0443,  1.7453,  3.6962,  0.80);

// Initialize Ocean Caustics Animation Values
ocean_caustics_animation_value = 0;
ocean_caustics_animation_index = irandom(CelestialSimulator.ocean_caustics_animation_count);

// Initialize Planet Cloud Spawn Sphere
var temp_clouds_spawn_sphere = geodesic_icosphere_create(clouds_spawn_resolution);
clouds_spawn_sphere_uvs = temp_clouds_spawn_sphere.vertex_uvs;

// Initialize Planet Clouds Depth Sorting Arrays
clouds_index_array = array_create(0);

// Initialize Planet Clouds Rendering DS Lists
clouds_render_u_list = ds_list_create();
clouds_render_v_list = ds_list_create();
clouds_render_height_list = ds_list_create();
clouds_render_radius_list = ds_list_create();
clouds_render_density_list = ds_list_create();
clouds_render_absorption_list = ds_list_create();

// Initialize Planet Clouds Behavioural Properties & Group Arrays
clouds_density_array = array_create(clouds_count);
clouds_absorption_array = array_create(clouds_count);
clouds_position_u_array = array_create(clouds_count);
clouds_position_v_array = array_create(clouds_count);
clouds_position_height_array = array_create(clouds_count);
clouds_rotation_array = array_create(clouds_count);

clouds_group_count_array = array_create(clouds_count);
clouds_group_radius_array = array_create(clouds_count, -1);
clouds_group_height_array = array_create(clouds_count, -1);
clouds_group_bearing_array = array_create(clouds_count, -1);
clouds_group_distance_array = array_create(clouds_count, -1);

// (DEBUG, FIND ANOTHER WAY TO DO THIS LATER) Spawn Planet Clouds via Groups to create Naturalistic Clustering
if (clouds)
{
	// Populate Planet Clouds Behavioural Properties & Group Arrays
	var temp_cloud_index = 0;
	
	repeat (clouds_count)
	{
		// Initialize Cloud Group's Behavioural Properties
		clouds_density_array[temp_cloud_index] = 1.0;
		clouds_absorption_array[temp_cloud_index] = 1.0;
		
		// Initialize Cloud Group's Sphere UV Position and Height
		var temp_cloud_group_position_uv = clouds_spawn_sphere_uvs[irandom_range(0, array_length(temp_clouds_spawn_sphere.vertices) - 1)];
		var temp_cloud_group_position_height = random_range(16, 18);
		
		clouds_position_u_array[temp_cloud_index] = temp_cloud_group_position_uv[0];
		clouds_position_v_array[temp_cloud_index] = temp_cloud_group_position_uv[1];
		clouds_position_height_array[temp_cloud_index] = temp_cloud_group_position_height;
		clouds_rotation_array[temp_cloud_index] = random(360);
		
		// Initialize Cloud Group's Individual Count
		var temp_cloud_group_count = irandom_range(5, 12);
		
		clouds_group_count_array[temp_cloud_index] = temp_cloud_group_count;
		
		// Initialize Cloud Group's Cluster Arrays
		var temp_cloud_group_radius_array = array_create(temp_cloud_group_count);
		var temp_cloud_group_height_array = array_create(temp_cloud_group_count);
		var temp_cloud_group_bearing_array = array_create(temp_cloud_group_count);
		var temp_cloud_group_distance_array = array_create(temp_cloud_group_count);
		
		// Populate Cloud Group's Cluster Arrays
		var temp_cloud_group_individual_index = 0;
		
		repeat (temp_cloud_group_count)
		{
			// Initialize Cloud Cluster Individual's Behavioural Properties within Cloud Group
			var temp_cloud_individual_radius = random_range(16, 30);
			var temp_cloud_individual_height = random_range(-3, 3);
			var temp_cloud_individual_bearing = random(360);
			var temp_cloud_individual_distance = random_range(3, 10);
			
			// Index Cloud Cluster Individual's Behavioural Properties to Cloud Group's Cluster Arrays
			temp_cloud_group_radius_array[temp_cloud_group_individual_index] = temp_cloud_individual_radius;
			temp_cloud_group_height_array[temp_cloud_group_individual_index] = temp_cloud_individual_height;
			temp_cloud_group_bearing_array[temp_cloud_group_individual_index] = temp_cloud_individual_bearing;
			temp_cloud_group_distance_array[temp_cloud_group_individual_index] = temp_cloud_individual_distance;
			
			// Increment Cloud Group's Individual Index
			temp_cloud_group_individual_index++;
		}
		
		// Index Cloud Group's Cluster Lists within Planet's Cloud Group Arrays
		clouds_group_radius_array[temp_cloud_index] = temp_cloud_group_radius_array;
		clouds_group_height_array[temp_cloud_index] = temp_cloud_group_height_array;
		clouds_group_bearing_array[temp_cloud_index] = temp_cloud_group_bearing_array;
		clouds_group_distance_array[temp_cloud_index] = temp_cloud_group_distance_array;
		
		// Increment Cloud Index
		temp_cloud_index++;
	}
}
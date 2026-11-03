/// @description Arc Projectile Shell Combat Action Initialization
// Initializes the Arc Projectile Shell Combat Action for Celestial Simulator Behaviour and Rendering

// Arc Projectile Celestial Combat Action Initialization Behaviour
event_inherited();

// Combat Action Functions
combat_action_end = function()
{
	// Check if Combat Action's Battle Instance still exists
	if (!instance_exists(battle_instance))
	{
		// Exit Arc Projectile's Impact Effect Instantiation & Behaviour
		return;
	}
	
	// Iterate and Initialize Impact Smoke Cloud Layers
	var temp_smoke_cloud_layer_index = smoke_cloud_layer_offset;
	
	repeat (smoke_cloud_layer_count)
	{
		// Establish Smoke Cloud Layer Vertical Position
		var temp_smoke_cloud_y = y + temp_smoke_cloud_layer_index * 3;
		
		// Instantiate Smoke Cloud Layer Instance
		var temp_smoke_cloud_struct = 
		{
			smoke_column_spawn_min: temp_smoke_cloud_layer_index == floor(smoke_cloud_layer_count / 2) ? 1 : 0,	
			smoke_column_spawn_max: temp_smoke_cloud_layer_index == floor(smoke_cloud_layer_count / 2) ? 3 : 0,	
		};
		
		var temp_smoke_cloud_instance = instance_create_depth(x, temp_smoke_cloud_y, 0, oCelestialCombatAction_SmokeCloud, temp_smoke_cloud_struct);
		
		// Index Arc Projectile's Smoke Cloud Layer Combat Action Instance within the Celestial Battle's Combat Actions Array
		array_push(battle_instance.battle_combat_actions, temp_smoke_cloud_instance);
		temp_smoke_cloud_instance.battle_instance = battle_instance;
		
		// Set the Arc Projectile's Smoke Cloud Layer Vertical Depth
		temp_smoke_cloud_instance.vertical_depth_y = temp_smoke_cloud_y;
		temp_smoke_cloud_instance.vertical_depth_offset = 2;
		
		// Increment Smoke Cloud Layer Index
		temp_smoke_cloud_layer_index++;
	}
	
	// Check if Combat Action has a Hitmarker Shrapnel Object Assigned
	if (hitmarker_shrapnel_object != noone)
	{
		// Initialize Arc Projectile's Hitmarker Shrapnel Combat Action Instance
		var temp_hitmarker_shrapnel_instance = instance_create_depth(x, y, 0, hitmarker_shrapnel_object);
		
		// Index Arc Projectile's Hitmarker Shrapnel Combat Action Instance within the Celestial Battle's Combat Actions Array
		array_push(battle_instance.battle_combat_actions, temp_hitmarker_shrapnel_instance);
		temp_hitmarker_shrapnel_instance.battle_instance = battle_instance;
		
		// Randomize Arc Projectile's Hitmarker Shrapnel Rotation
		temp_hitmarker_shrapnel_instance.image_angle = random_range(-25, 25);
		
		// Set the Arc Projectile's Hitmarker Shrapnel Vertical Depth
		temp_hitmarker_shrapnel_instance.vertical_depth_y = y;
		temp_hitmarker_shrapnel_instance.vertical_depth_offset = 2.04;
	}
	
	// Check if Combat Action has a Hitmarker Ground Collision Object Assigned
	if (hitmarker_ground_collision_object != noone)
	{
		// Initialize Arc Projectile's Hitmarker Ground Collision Combat Action Instance
		var temp_hitmarker_ground_collision_instance = instance_create_depth(x, y, 0, hitmarker_ground_collision_object);
		
		// Index Arc Projectile's Hitmarker Ground Collision Combat Action Instance within the Celestial Battle's Combat Actions Array
		array_push(battle_instance.battle_combat_actions, temp_hitmarker_ground_collision_instance);
		temp_hitmarker_ground_collision_instance.battle_instance = battle_instance;
		
		// Set the Arc Projectile's Hitmarker Ground Collision Vertical Depth
		temp_hitmarker_ground_collision_instance.vertical_depth_y = y;
		temp_hitmarker_ground_collision_instance.vertical_depth_offset = 2.05;
	}
}


/// @description Smoke Cloud Combat Action Initialization
// Initializes the Smoke Cloud Combat Action for Celestial Simulator Behaviour and Rendering

// Smoke Particle Celestial Combat Action Initialization Behaviour
event_inherited();

// Establish randomized spawn number of Smoke Particles
var temp_smoke_particle_spawn_num = irandom_range(smoke_particle_spawn_min, smoke_particle_spawn_max);

// Establish Smoke Particle Combat Action Instance's Maximum Lifespan (Default -1, No Lifespan)
var temp_smoke_particle_lifespan_max = -1;

// Iterate through Smoke Column Initialization Behaviour
var temp_smoke_column_count = irandom_range(smoke_column_spawn_min, smoke_column_spawn_max);
var temp_smoke_column_particle_spawn_num = 0;

repeat (temp_smoke_column_count)
{
	// Establish Smoke Column Length & Direction
	var temp_smoke_column_length = random_range(smoke_column_length_min, smoke_column_length_max);
	var temp_smoke_column_direction = random_range(smoke_particle_direction_min, smoke_particle_direction_max);
	
	// Calculate Smoke Column Angle & Travel Length
	rot_prefetch(temp_smoke_column_direction);
	
	var temp_smoke_column_w_travel = smoke_column_sublength * rot_point_x(1, 0);
	var temp_smoke_column_h_travel = smoke_column_sublength * rot_point_y(1, 0);
	
	// Establish Smoke Column Size & Position Variables
	var temp_smoke_column_size = 1;
	var temp_smoke_column_position_x = temp_smoke_column_w_travel;
	var temp_smoke_column_position_y = temp_smoke_column_h_travel;
	
	// Iterate through Smoke Column's Smoke Particle Population Initialization Behaviour
	while (temp_smoke_column_length > 0)
	{
		// Establish Smoke Particle Render Toggle
		array_push(smoke_particle_render, true);
		
		// Establish Smoke Particle's Image Index
		array_push(smoke_particle_image_index, irandom(sprite_get_number(sprite_index) - 1));
		
		// Establish Smoke Particle's Position (Offset from Combat Action Instance's Position)
		array_push(smoke_particle_x, temp_smoke_column_position_x);
		array_push(smoke_particle_y, temp_smoke_column_position_y);
		
		// Establish Smoke Particle's Horizontal and Vertical Scale from Smoke Particle's Size
		var temp_smoke_column_particle_size = lerp(smoke_particle_size_min, smoke_particle_size_max, power(temp_smoke_column_size, 2));
		array_push(smoke_particle_xscale, temp_smoke_column_particle_size * (random(1.0) > 0.5 ? 1 : -1));
		array_push(smoke_particle_yscale, temp_smoke_column_particle_size * (random(1.0) > 0.5 ? 1 : -1));
		
		// Establish Smoke Particle's Horizontal and Vertical Velocity from Smoke Particle's Random Direction and Velocity
		var temp_smoke_column_particle_velocity = power(1 - temp_smoke_column_size, 3) * smoke_column_particle_velocity;
		array_push(smoke_particle_velocity_x, temp_smoke_column_particle_velocity * rot_point_x(1, 0));
		array_push(smoke_particle_velocity_y, temp_smoke_column_particle_velocity * rot_point_y(1, 0));
		
		// Establish Smoke Particle's Rotation
		array_push(smoke_particle_angle, random(360));
		
		// Establish Smoke Particle's Color & Transparency
		array_push(smoke_particle_color, c_white);
		array_push(smoke_particle_alpha, 1);
		
		// Establish Smoke Particle's Lifespan & Timer
		var temp_smoke_column_particle_lifespan = random_range(smoke_particle_lifespan_min, smoke_particle_lifespan_max);
		
		array_push(smoke_particle_lifespan, temp_smoke_column_particle_lifespan);
		array_push(smoke_particle_timer, 0);
		
		// Update Smoke Particle Combat Action Instance's Maximum Lifespan
		temp_smoke_particle_lifespan_max = max(temp_smoke_column_particle_lifespan, temp_smoke_particle_lifespan_max);
		
		// Increment Smoke Column Particle Spawn Num
		temp_smoke_column_particle_spawn_num++;
		
		// Move Smoke Column's Spawn Position by Smoke Column's Sublength Travel Distance
		temp_smoke_column_position_x += temp_smoke_column_w_travel;
		temp_smoke_column_position_y += temp_smoke_column_h_travel;
		
		// Reduce Smoke Column's Spawn Size by Size Reduction Multiplier
		temp_smoke_column_size *= smoke_column_size_reduction_mult;
		
		// Decrement Smoke Column's Remaining Length by Smoke Column Sublength
		temp_smoke_column_length -= smoke_column_sublength;
	}
}

// Iterate through Smoke Particle Population Initialization Behaviour
repeat (temp_smoke_particle_spawn_num)
{
	// Establish Smoke Particle Render Toggle
	array_push(smoke_particle_render, true);
	
	// Establish Smoke Particle's Image Index
	array_push(smoke_particle_image_index, irandom(sprite_get_number(sprite_index) - 1));
	
	// Establish Smoke Particle's Position (Offset from Combat Action Instance's Position)
	array_push(smoke_particle_x, lerp(0, smoke_particle_horizontal_random_offset, power(random(1), 2)) * (random(1.0) > 0.5 ? 1 : -1) + smoke_particle_horizontal_offset);
	array_push(smoke_particle_y, lerp(0, smoke_particle_vertical_random_offset, power(random(1), 2)) * (random(1.0) > 0.5 ? 1 : -1) + smoke_particle_vertical_offset);
	
	// Establish Smoke Particle's Randomized Size-Velocity Relationship Value (Bigger Smoke Particles are Slow, Smaller Smoke Particles are Fast)
	var temp_particle_size_and_velocity_value = random(1);
	
	// Establish Smoke Particle's Horizontal and Vertical Scale from Smoke Particle's Size
	var temp_smoke_particle_size = lerp(smoke_particle_size_max, smoke_particle_size_min, power(temp_particle_size_and_velocity_value, 2));
	array_push(smoke_particle_xscale, temp_smoke_particle_size * (random(1.0) > 0.5 ? 1 : -1));
	array_push(smoke_particle_yscale, temp_smoke_particle_size * (random(1.0) > 0.5 ? 1 : -1));
	
	// Establish Smoke Particle's Horizontal and Vertical Velocity from Smoke Particle's Random Direction and Velocity
	var temp_smoke_particle_direction = random_range(smoke_particle_direction_min, smoke_particle_direction_max);
	var temp_smoke_particle_velocity = lerp(smoke_particle_velocity_min, smoke_particle_velocity_max, power(temp_particle_size_and_velocity_value, 3));
	
	rot_prefetch(temp_smoke_particle_direction);
	
	array_push(smoke_particle_velocity_x, temp_smoke_particle_velocity * rot_point_x(1, 0));
	array_push(smoke_particle_velocity_y, temp_smoke_particle_velocity * rot_point_y(1, 0));
	
	// Establish Smoke Particle's Rotation
	array_push(smoke_particle_angle, random(360));
	
	// Establish Smoke Particle's Color & Transparency
	array_push(smoke_particle_color, c_white);
	array_push(smoke_particle_alpha, 1);
	
	// Establish Smoke Particle's Lifespan & Timer
	var temp_smoke_particle_lifespan = random_range(smoke_particle_lifespan_min, smoke_particle_lifespan_max);
	
	array_push(smoke_particle_lifespan, temp_smoke_particle_lifespan);
	array_push(smoke_particle_timer, 0);
	
	// Update Smoke Particle Combat Action Instance's Maximum Lifespan
	temp_smoke_particle_lifespan_max = max(temp_smoke_particle_lifespan, temp_smoke_particle_lifespan_max);
}

// Update Smoke Particle Count
smoke_particle_count = temp_smoke_particle_spawn_num + temp_smoke_column_particle_spawn_num;

// Update Smoke Particle Combat Action Instance's Action Duration & Timer
action_duration = temp_smoke_particle_lifespan_max;
action_timer = action_duration;


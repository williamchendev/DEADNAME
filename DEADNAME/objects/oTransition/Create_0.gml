/// @description Transition Init Event
// Initializes the Transition for Room Switch Behaviour and Rendering

#macro TransitionRoomStepDelay 2
#macro TransitionCelestialSimDeactivateStepDelay 4

// Transition Singleton Behaviour
if (instance_exists(GameManager.transition_instance))
{
	// Destroy Transition and Exit Behaviour
	instance_destroy();
	return;
}

GameManager.transition_instance = id;

// Pause Celestial Simulator
CelestialSimulator.global_clock_delta_time_multiplier = 0;

// Transition Variables
transition_exit = true;

// Animation Variables
animation_timer = transition_exit_animation_duration;

// Step Variables
room_goto_active = false;
room_goto_step = 0;

celestial_sim_deactivate_active = false;
celestial_sim_deactivate_step = 0;

// Triangle Animation Variables
triangle_animation_angle = 0;
triangle_animation_length = 0;

// Transition Functions
transition_animation_behaviour = function()
{
	// Calculate Triangle Animation Behaviour
	triangle_animation_angle += (transition_exit ? 1 : -1) * 12 * frame_delta;
	triangle_animation_length += (transition_exit ? 1 : -1) * 3 * frame_delta;
	triangle_animation_length *= power((transition_exit ? 1.3 : 0.7), frame_delta);
	
	// Triangle Size must be zero or larger
	triangle_animation_length = max(triangle_animation_length, 0);
	
	// Calculate Triangle Vertex Positions
	var temp_tri_ax = lengthdir_x(triangle_animation_length, triangle_animation_angle) + GameManager.game_width * 0.5;
	var temp_tri_ay = lengthdir_y(triangle_animation_length, triangle_animation_angle) + GameManager.game_height * 0.5;
	
	var temp_tri_bx = lengthdir_x(triangle_animation_length, triangle_animation_angle + 120) + GameManager.game_width * 0.5;
	var temp_tri_by = lengthdir_y(triangle_animation_length, triangle_animation_angle + 120) + GameManager.game_height * 0.5;
	
	var temp_tri_cx = lengthdir_x(triangle_animation_length, triangle_animation_angle + 240) + GameManager.game_width * 0.5;
	var temp_tri_cy = lengthdir_y(triangle_animation_length, triangle_animation_angle + 240) + GameManager.game_height * 0.5;
	
	// Draw Triangle
	draw_triangle_color(temp_tri_ax, temp_tri_ay, temp_tri_bx, temp_tri_by, temp_tri_cx, temp_tri_cy, c_black, c_black, c_black, false);
}

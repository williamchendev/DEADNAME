/// @description Transition Update Event
// Calculates and Performs the Transition's Animation and Room Switch Behaviour

// Decrement Animation Timer
animation_timer -= frame_delta;

// Check if Transition's Animation is Finished
if (animation_timer <= 0)
{
	// Check if Transition is the starting "Exit" Animation or the post Room Switch "Entry" Animation
	if (transition_exit)
	{
		// Set Room Switch Behaviour Active
		room_goto_active = true;
		room_goto_step = TransitionRoomStepDelay;
		
		// Check if Transition Room is Celestial
		if (transition_room_id == _Celestial)
		{
			// Activate Celestial Simulator
			CelestialSimulator.celestial_sim_activate();
		}
		else
		{
			// Check if Celestial Simulator is already Deactivated
			if (CelestialSimulator.deactivated)
			{
				// Activate Celestial Simulator
				CelestialSimulator.celestial_sim_activate();
			}
			
			// Set Celestial Simulator Deactivate Behaviour Active
			celestial_sim_deactivate_active = true;
			celestial_sim_deactivate_step = TransitionCelestialSimDeactivateStepDelay;
		}
		
		// Toggle that the Transition is no longer the "Exit" Animation
		transition_exit = false;
		
		// Reset Transition's Animation Timer for the Transition's Entry Animation
		animation_timer = transition_entry_animation_duration;
	}
	else
	{
		// Check if Transition Room is Celestial
		if (transition_room_id == _Celestial)
		{
			CelestialSimulator.global_clock_delta_time_multiplier = 1;
		}
		
		// Reset Game Manager's Transition Instance
		GameManager.transition_instance = noone;
		
		// Destroy Transition and Exit Behaviour
		instance_destroy();
		return;
	}
}

// Check if Room Switch Behaviour is Active
if (room_goto_active)
{
	// Decrement Room Switch Step Count
	room_goto_step--;
	
	// Check if Room Switch Behaviour is Ready
	if (room_goto_step <= 0)
	{
		// Room Switch Behaviour
		room_goto(transition_room_id);
		
		// Disable Room Switch
		room_goto_active = false;
	}
}

// Check if Celestial Simulator Deactivate Behaviour is Active
if (celestial_sim_deactivate_active)
{
	// Decrement Celestial Simulator Deactivate Step Count
	celestial_sim_deactivate_step--;
	
	// Check if Celestial Simulator Deactivate Behaviour is Ready
	if (celestial_sim_deactivate_step <= 0)
	{
		// Deactivate Celestial Simulator
		CelestialSimulator.celestial_sim_deactivate();
		
		// Disable Celestial Simulator Deactivate
		celestial_sim_deactivate_active = false;
	}
}

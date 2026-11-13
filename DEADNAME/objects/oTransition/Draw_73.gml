/// @description Transition Render Event
// Renders the Transition to the Lighting Engine's UI Surface

// Save Current GPU State
gpu_push_state();

// Set Default Blendmode
gpu_set_blendmode(bm_normal);

// Set UI Surface as Surface Target
surface_set_target(LightingEngine.ui_surface);

// Draw Transition
transition_animation_behaviour();

// Reset Surface Target
surface_reset_target();

// Load Previous GPU State
gpu_pop_state();


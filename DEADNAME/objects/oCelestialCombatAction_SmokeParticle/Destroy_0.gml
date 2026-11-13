/// @description Smoke Particle Destroy Event
// Clears all of the Smoke Particle Arrays used for Rendering and Performing the Smoke Particle's Behaviours

// Default Celestial Combat Action Destroy Behaviour
event_inherited();

// Delete Smoke Particle Arrays
array_resize(smoke_particle_render, 0);
array_resize(smoke_particle_image_index, 0);
array_resize(smoke_particle_x, 0);
array_resize(smoke_particle_y, 0);
array_resize(smoke_particle_xscale, 0);
array_resize(smoke_particle_yscale, 0);
array_resize(smoke_particle_angle, 0);
array_resize(smoke_particle_alpha, 0);
array_resize(smoke_particle_color, 0);
array_resize(smoke_particle_velocity_x, 0);
array_resize(smoke_particle_velocity_y, 0);
array_resize(smoke_particle_lifespan, 0);
array_resize(smoke_particle_timer, 0);

smoke_particle_render = -1;
smoke_particle_image_index = -1;
smoke_particle_x = -1;
smoke_particle_y = -1;
smoke_particle_xscale = -1;
smoke_particle_yscale = -1;
smoke_particle_angle = -1;
smoke_particle_alpha = -1;
smoke_particle_color = -1;
smoke_particle_velocity_x = -1;
smoke_particle_velocity_y = -1;
smoke_particle_lifespan = -1;
smoke_particle_timer = -1;


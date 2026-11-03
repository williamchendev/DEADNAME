/// @description Smoke Particle Combat Action Initialization
// Initializes the Smoke Particle Combat Action for Celestial Simulator Behaviour and Rendering

// Default Celestial Combat Action Initialization Behaviour
event_inherited();

// Celestial Battle Choreography Stack Type
choreography_stack_type = CelestialBattleChoreographyStackType.SmokeParticle;

// Initialize Smoke Particle's Render Array
smoke_particle_render = array_create(0);

// Initialize Smoke Particle's Rendering Variable Arrays
smoke_particle_image_index = array_create(0);
smoke_particle_x = array_create(0);
smoke_particle_y = array_create(0);
smoke_particle_xscale = array_create(0);
smoke_particle_yscale = array_create(0);
smoke_particle_angle = array_create(0);
smoke_particle_alpha = array_create(0);
smoke_particle_color = array_create(0);

// Initialize Smoke Particle's Physics Variable Arrays
smoke_particle_velocity_x = array_create(0);
smoke_particle_velocity_y = array_create(0);
smoke_particle_lifespan = array_create(0);
smoke_particle_timer = array_create(0);


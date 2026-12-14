// DEBUG DO NOT USE THIS - REPLACE LATER
enum PlanetBiome
{
	Terrestrial_Rainforest,
	Terrestrial_Forest,
	Terrestrial_Woodland,
	Terrestrial_Shrubland,
	Terrestrial_Savannah,
	Terrestrial_Grassland,
	Terrestrial_Wetlands,
	Terrestrial_SaltMarsh,
	Terrestrial_Bog,
	Terrestrial_Tundra,
	Terrestrial_Desert,
	Terrestrial_Arcology,
	Marine_ShallowOcean,
	Marine_Estuary,
	Marine_Reef,
	Marine_DeepOcean,
	Marine_Abyssal
}

enum PlanetTemperature
{
	CosmicCold,
	InhospitablyCold,
	ExtremeCold,
	BrutalCold,
	UncomfortablyCold,
	Chilly,
	WilliamIdeal,
	Warm,
	UncomfortablyHot,
	BrutalHot,
	ExtremeHot,
	InhospitablyHot,
	CosmicHot
}

function geodesic_icosphere_biome_is_marine(biome)
{
	switch (biome)
	{ 
		case PlanetBiome.Marine_ShallowOcean:
		case PlanetBiome.Marine_Estuary:
		case PlanetBiome.Marine_Reef:
		case PlanetBiome.Marine_DeepOcean:
		case PlanetBiome.Marine_Abyssal:
			return true;
		default:
			return false;
	}
}

// Celestial Microclimate Enums
enum CelestialBiomeType
{
	None,
	Forrest,
	Sand,
	Cold
}

global.celestial_biomes[CelestialBiomeType.None] =
{
	// Biome Variables
	biome_name: "None",
	
	// Render Variables
	biome_diffuse: c_black,
	biome_roughness: 0.5,
	
	//biome_diffuse_r: biome_diffuse,
	//biome_diffuse_g: biome_diffuse,
	//biome_diffuse_b: biome_diffuse,
};

// Celestial Microclimate Functions
/// @function celestial_microclimate_biome_get_movement_cost_modifier(celestial_microclimate_biome_type);
/// @description Finds the Movement Cost Modifier of the given Celestial Microclimate Biome Type
/// @param {CelestialBiomeType} celestial_microclimate_biome_type The Celestial Microclimate Biome Type to find the Movement Cost Modifier of
/// @returns {real} Returns the Movement Cost Modifier of the given Biome
function celestial_microclimate_biome_get_movement_cost_modifier(celestial_microclimate_biome_type)
{
	// Establish Default Microclimate Biome Movement Power Cost Modifier
	var temp_movement_cost_modifier = 1;
	
	// Find Microclimate Biome Movement Power Cost Modifier
	switch (celestial_microclimate_biome_type)
	{
		case CelestialBiomeType.None:
		default:
			temp_movement_cost_modifier = 2;
			break;
	}
	
	// Return Movement Power Cost Modifier
	return temp_movement_cost_modifier;
}

/// @function celestial_microclimate_biome_get_land_combat_size(celestial_microclimate_biome_type);
/// @description Finds the Land Combat Size of the given Celestial Microclimate Biome Type
/// @param {CelestialBiomeType} celestial_microclimate_biome_type The Celestial Microclimate Biome Type to find the Land Combat Size of
/// @returns {real} Returns the Land Combat Size of the given Biome
function celestial_microclimate_biome_get_land_combat_size(celestial_microclimate_biome_type)
{
	// Establish Default Microclimate Biome Combat Size
	var temp_combat_size = 30;
	
	// Find Microclimate Biome Combat Size
	switch (celestial_microclimate_biome_type)
	{
		case CelestialBiomeType.None:
		default:
			temp_combat_size = 30;
			break;
	}
	
	// Return Combat Size
	return temp_combat_size;
}

/// @function celestial_microclimate_biome_get_sea_combat_size(celestial_microclimate_biome_type);
/// @description Finds the Sea Combat Size of the given Celestial Microclimate Biome Type
/// @param {CelestialBiomeType} celestial_microclimate_biome_type The Celestial Microclimate Biome Type to find the Sea Combat Size of
/// @returns {real} Returns the Sea Combat Size of the given Biome
function celestial_microclimate_biome_get_sea_combat_size(celestial_microclimate_biome_type)
{
	// Establish Default Microclimate Biome Combat Size
	var temp_combat_size = 30;
	
	// Find Microclimate Biome Combat Size
	switch (celestial_microclimate_biome_type)
	{
		case CelestialBiomeType.None:
		default:
			temp_combat_size = 30;
			break;
	}
	
	// Return Combat Size
	return temp_combat_size;
}

/// @function celestial_microclimate_biome_get_air_combat_size(celestial_microclimate_biome_type);
/// @description Finds the Air Combat Size of the given Celestial Microclimate Biome Type
/// @param {CelestialBiomeType} celestial_microclimate_biome_type The Celestial Microclimate Biome Type to find the Air Combat Size of
/// @returns {real} Returns the Air Combat Size of the given Biome
function celestial_microclimate_biome_get_air_combat_size(celestial_microclimate_biome_type)
{
	// Establish Default Microclimate Biome Combat Size
	var temp_combat_size = 30;
	
	// Find Microclimate Biome Combat Size
	switch (celestial_microclimate_biome_type)
	{
		case CelestialBiomeType.None:
		default:
			temp_combat_size = 30;
			break;
	}
	
	// Return Combat Size
	return temp_combat_size;
}


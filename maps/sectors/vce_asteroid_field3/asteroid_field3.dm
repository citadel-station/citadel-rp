/datum/map/sector/asteroid_field3
	id = "asteroidfield3"
	name = "Sector - Asteroid Field Gamma"
	width = 192
	height = 192
	levels = list(
		/datum/map_level/sector/asteroid_field3,
	)

/datum/map_level/sector/asteroid_field3
	id = "asteroidfield3"
	name = "Sector Crucis Expanse - Asteroid field Gamma"
	display_name = "Asteroid field Gamma"
	path = "maps/sectors/vce_asteroid_field3/levels/asteroid_field3.dmm"
	base_turf = /turf/space
	base_area = /area/space

/datum/map_level/sector/asteroid_field3/on_loaded_immediate(z_index, list/datum/callback/additional_generation)
	. = ..()
	additional_generation?.Add(
		CALLBACK(
			GLOBAL_PROC,
			GLOBAL_PROC_REF(seed_submaps),
			list(z_index),
			200,
			/area/space,
		)
	)

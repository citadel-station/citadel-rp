/datum/gm_action/gravity
	name = "gravity failure"
	departments = list(DEPARTMENT_EVERYONE)
	length = 600
	var/list/zLevels

/datum/gm_action/gravity/set_up()
	length = rand(length, length * 5)
	// Setup which levels we will disrupt gravit on.
	// Only true space stations / ships are affected, not planet-based stations.
	zLevels = list()
	if(!SSplanets.any_levels_on_planet((LEGACY_MAP_DATUM).station_levels))
		zLevels = (LEGACY_MAP_DATUM).station_levels.Copy()

/datum/gm_action/gravity/announce()
	command_announcement.Announce("Feedback surge detected in mass-distributions systems. Artificial gravity has been disabled whilst the system \
	reinitializes. Please stand by while the gravity system reinitializes.", "Gravity Failure")

/datum/gm_action/gravity/start()
	..()
	gravity_is_on = 0
	for(var/area/A in GLOB.sortedAreas)
		if(A.z in zLevels)
			A.gravitychange(gravity_is_on, A)

/datum/gm_action/gravity/end()
	if(!gravity_is_on)
		gravity_is_on = 1

		for(var/area/A in GLOB.sortedAreas)
			if(A.z in zLevels)
				A.gravitychange(gravity_is_on, A)

		command_announcement.Announce("Gravity generators are again functioning within normal parameters. Sorry for any inconvenience.", "Gravity Restored")

/datum/gm_action/gravity/get_weight()
	// Never picked on planet-based stations.
	if(SSplanets.any_levels_on_planet((LEGACY_MAP_DATUM).station_levels))
		return 0
	return 30 + (metric.count_people_in_department(DEPARTMENT_EVERYONE) * 20)

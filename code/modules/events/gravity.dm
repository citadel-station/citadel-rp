/datum/event/gravity
	announceWhen = 5
	var/list/zLevels

/datum/event/gravity/setup()
	endWhen = rand(15, 60)
	// Setup which levels we will disrupt gravit on.
	// Only true space stations / ships are affected, not planet-based stations.
	zLevels = list()
	if(!SSplanets.any_levels_on_planet((LEGACY_MAP_DATUM).station_levels))
		zLevels = (LEGACY_MAP_DATUM).station_levels.Copy()

/datum/event/gravity/announce()
	command_announcement.Announce("Feedback surge detected in mass-distributions systems. Artificial gravity has been disabled whilst the system \
	reinitializes. Please stand by while the gravity system reinitializes.", "Gravity Failure")

/datum/event/gravity/start()
	gravity_is_on = 0
	for(var/area/A in GLOB.sortedAreas)
		if(A.z in zLevels)
			A.gravitychange(gravity_is_on, A)
			if(prob(50))
				SEND_SOUND(A, sound('sound/effects/creak1.ogg'))
			else if (prob(33))
				SEND_SOUND(A, sound('sound/effects/creak2.ogg'))
			else
				SEND_SOUND(A, sound('sound/effects/creak3.ogg'))


/datum/event/gravity/end()
	if(!gravity_is_on)
		gravity_is_on = 1

		for(var/area/A in GLOB.sortedAreas)
			if(A.z in zLevels)
				A.gravitychange(gravity_is_on, A)

		command_announcement.Announce("Gravity generators are again functioning within normal parameters. We apologize for the inconvenience.", "Gravity Restored")

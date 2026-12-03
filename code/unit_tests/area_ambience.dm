/// Area ambience and forced_ambience must be lists (or null for forced_ambience) of sound files / sound datums.
/// Assigning a bare file (e.g. `ambience = 'sound/foo.ogg'`) or null runtimes in /area/proc/play_ambience.
/// Checks every area typepath's compile-time value, independent of whether the map uses it,
/// then every area instance in the world for runtime-modified values.
/datum/unit_test/area_ambience

/datum/unit_test/area_ambience/Run()
	// typepath-level: initial() of a list var may come back null, so only flag values that are definitely wrong (non-null, non-list).
	for(var/area/path as anything in typesof(/area))
		var/initial_ambience = initial(path.ambience)
		if(!isnull(initial_ambience) && !islist(initial_ambience))
			TEST_FAIL("[path] has non-list ambience ([initial_ambience]); wrap it in list() or use an AMBIENCE_* define.")
		var/initial_forced = initial(path.forced_ambience)
		if(!isnull(initial_forced) && !islist(initial_forced))
			TEST_FAIL("[path] has non-list forced_ambience ([initial_forced]); wrap it in list() or use an AMBIENCE_* define.")
	// instance-level: catches null ambience and invalid entries.
	for(var/area/A in world)
		check_list(A, "ambience", A.ambience, FALSE)
		check_list(A, "forced_ambience", A.forced_ambience, TRUE)

/datum/unit_test/area_ambience/proc/check_list(area/A, var_name, value, nullable)
	if(isnull(value))
		if(!nullable)
			TEST_FAIL("[A] ([A.type]) has null [var_name]; it must be a list.")
		return
	if(!islist(value))
		TEST_FAIL("[A] ([A.type]) has non-list [var_name] ([value]); wrap it in list() or use an AMBIENCE_* define.")
		return
	for(var/entry in value)
		if(!isfile(entry) && !istext(entry) && !istype(entry, /sound))
			TEST_FAIL("[A] ([A.type]) has invalid entry [entry] in [var_name]; expected a sound file or /sound.")

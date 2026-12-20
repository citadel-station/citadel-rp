/atom
	// Text-to-bark sounds
	var/sound/vocal_bark
	var/vocal_bark_id
	var/vocal_pitch = 1
	var/vocal_pitch_range = 0.2 //Actual pitch is (pitch - (vocal_pitch_range*0.5)) to (pitch + (vocal_pitch_range*0.5))
	var/vocal_volume = 70 //Baseline. This gets modified by yelling and other factors
	var/vocal_speed = 4 //Lower values are faster, higher values are slower
	var/vocal_current_bark //When barks are queued, this gets passed to the bark proc. If vocal_current_bark doesn't match the args passed to the bark proc (if passed at all), then the bark simply doesn't play. Basic curtailing of spam~


/**
 * shim until saycode rewrite
 */
// todo: refactor this shit to be unified saycode, christ
/atom/proc/atom_say(message, datum/prototype/language/L)
	if(!message)
		return
	var/list/speech_bubble_hearers = list()
	var/list/hearers = get_hearers_in_view(MESSAGE_RANGE_COMBAT_LOUD, src)
	var/no_runechat = FALSE
	for(var/mob/M in hearers)
		var/processed = message
		if(L && !(L in M.languages))
			processed = L.scramble(message)
			no_runechat = TRUE
		M.show_message("<span class='game say'><span class='name'>[src]</span> [L?.speech_verb || atom_say_verb], \"[processed]\"</span>", 2, null, 1)
		if(M.client)
			speech_bubble_hearers += M.client

	if(SEND_SIGNAL(src, COMSIG_ATOM_QUEUE_BARK, hearers, args) || vocal_bark || vocal_bark_id)
		var/barks = min(round((LAZYLEN(message) / vocal_speed)) + 1, BARK_MAX_BARKS)
		var/total_delay
		vocal_current_bark = world.time //this is juuuuust random enough to reliably be unique every time send_speech() is called, in most scenarios
		for(var/i in 1 to barks)
			if(total_delay > BARK_MAX_TIME)
				break
			addtimer(CALLBACK(src, PROC_REF(bark), hearers, MESSAGE_RANGE_COMBAT_LOUD, vocal_volume, BARK_DO_VARY(vocal_pitch, vocal_pitch_range), vocal_current_bark), total_delay)
			total_delay += rand(DS2TICKS(vocal_speed / BARK_SPEED_BASELINE), DS2TICKS(vocal_speed / BARK_SPEED_BASELINE) + DS2TICKS(vocal_speed / BARK_SPEED_BASELINE)) TICKS

	if(length(speech_bubble_hearers) && !no_runechat)
		var/image/I = generate_speech_bubble(src, "[bubble_icon][say_test(message)]", FLY_LAYER)
		I.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA
		ASYNC
			flick_overlay_global(I, speech_bubble_hearers, 3 SECONDS)
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, animate_chat), message, null, FALSE, speech_bubble_hearers, 3 SECONDS)

/atom/proc/say_overhead(var/message, whispering, message_range = 7, var/datum/prototype/language/speaking = null, var/list/passed_hearing_list)
	var/italics
	if(whispering)
		italics = TRUE
	var/list/speech_bubble_hearers
	if(passed_hearing_list)
		speech_bubble_hearers = list()
		for(var/anything in passed_hearing_list)
			if(ismob(anything))
				var/mob/casted = anything
				speech_bubble_hearers += casted.client
			else if(istype(anything, /client))
				speech_bubble_hearers += anything
	else
		speech_bubble_hearers = list()
		for(var/mob/M in get_mobs_in_view(message_range, src))
			if(M.client)
				speech_bubble_hearers += M.client
	if(length(speech_bubble_hearers))
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, animate_chat), message, speaking, italics, speech_bubble_hearers, 30)

/proc/generate_speech_bubble(var/bubble_loc, var/speech_state, var/set_layer = FLOAT_LAYER)
	var/image/I = image('icons/mob/talk_vr.dmi', bubble_loc, speech_state, set_layer)
	I.appearance_flags |= (RESET_COLOR|PIXEL_SCALE)
	return I

/atom/proc/speech_bubble(bubble_state = "", bubble_loc = src, list/bubble_recipients = list())
	return

// atom emote
/atom/proc/atom_emote(message, saycode_type)
	if(!message)
		return
	var/list/speech_bubble_hearers = list()
	for(var/mob/M in get_hearers_in_view(MESSAGE_RANGE_COMBAT_LOUD, src))
		var/processed = message
		M.show_message("<span class='game say'><span class='name'>[src]</span> [processed]</span>", saycode_type, null, 1)
		if(M.client)
			speech_bubble_hearers += M.client

	if(length(speech_bubble_hearers))
		var/image/I = generate_speech_bubble(src, "[bubble_icon][say_test(message)]", FLY_LAYER)
		I.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA
		ASYNC
			flick_overlay_global(I, speech_bubble_hearers, 3 SECONDS)
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, animate_chat), message, null, FALSE, speech_bubble_hearers, 3 SECONDS)

/// Emits a bark to all mobs within hearers
/atom/proc/bark(list/hearers, distance, volume, pitch, queue_time)
	if(queue_time && vocal_current_bark != queue_time)
		return
	if(SEND_SIGNAL(src, COMSIG_ATOM_BARK, hearers, distance, volume, pitch))
		return //bark interception. this probably counts as some flavor of BDSM
	if(!vocal_bark)
		if(!vocal_bark_id || !set_bark(vocal_bark_id)) //just-in-time bark generation
			return
	volume = min(volume, 100)
	var/turf/T = get_turf(src)
	for(var/mob/M in hearers)
		if(T) // newplayers are in nullspace
			if(M.z != T.z)
				continue
			if(get_dist(M, T) > distance)
				continue
		M.playsound_local(T, vol = volume, vary = TRUE, frequency = pitch, falloff = BARK_SOUND_FALLOFF(distance), S = vocal_bark, distance_multiplier = 1, preference = /datum/game_preference_toggle/sfx/barks)

/// Sets the vocal bark for the atom, using the bark's ID
/atom/proc/set_bark(id)
	if(!id)
		return FALSE
	var/datum/bark/B = GLOB.bark_list[id]
	if(!B)
		return FALSE
	vocal_bark = sound(initial(B.soundpath))
	vocal_bark_id = id
	return vocal_bark

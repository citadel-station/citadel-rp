SUBSYSTEM_DEF(transfer)
	wait = 10 SECONDS
	name = "Transfer"
	var/timerbuffer = 0 //buffer for time check
	var/currenttick = 0
	var/shift_hard_end = 0
	var/shift_last_vote = 0
	/// Is the countdown to the next automatic transfer vote paused? Does not affect the hard end.
	var/vote_paused = FALSE
	/// Station time up to which the pause has already been accounted for in timerbuffer.
	var/vote_paused_at = 0

// should be a config someday lol
#define NUMBER_OF_VOTE_EXTENSIONS 2

/datum/controller/subsystem/transfer/Initialize()
	timerbuffer = config_legacy.vote_autotransfer_initial
	shift_hard_end = config_legacy.vote_autotransfer_initial + (config_legacy.vote_autotransfer_interval * NUMBER_OF_VOTE_EXTENSIONS) //Change this "1" to how many extend votes you want there to be.
	shift_last_vote = shift_hard_end - config_legacy.vote_autotransfer_interval
	return SS_INIT_SUCCESS

/datum/controller/subsystem/transfer/fire(resumed)
	currenttick = currenttick + 1
	update_paused_vote()
	if(STATION_TIME_PASSED() >= shift_hard_end - 1 MINUTE)
		init_shift_change(null, 1)
		shift_hard_end = timerbuffer + config_legacy.vote_autotransfer_interval //If shuttle somehow gets recalled, let's force it to call again next time a vote would occur.
		timerbuffer = timerbuffer + config_legacy.vote_autotransfer_interval //Just to make sure a vote doesn't occur immediately afterwords.
	else if(!vote_paused && STATION_TIME_PASSED() >= timerbuffer - 1 MINUTE)
		SSvote.autotransfer()
		timerbuffer = timerbuffer + config_legacy.vote_autotransfer_interval

/// While paused, pushes the next vote back by the time that has passed, so its countdown stays frozen.
/datum/controller/subsystem/transfer/proc/update_paused_vote()
	if(!vote_paused)
		return
	var/time_passed = STATION_TIME_PASSED()
	timerbuffer += time_passed - vote_paused_at
	vote_paused_at = time_passed

/// Pauses or resumes the countdown to the next automatic transfer vote.
/datum/controller/subsystem/transfer/proc/set_vote_paused(paused)
	if(vote_paused == paused)
		return FALSE
	update_paused_vote()
	vote_paused = paused
	vote_paused_at = STATION_TIME_PASSED()
	return TRUE

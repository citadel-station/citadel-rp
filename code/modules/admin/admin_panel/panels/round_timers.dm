//* This file is explicitly licensed under the MIT license. *//
//* Copyright (c) 2026 Citadel Station Developers           *//

ADMIN_VERB_DEF(round_timers, R_ADMIN, "Round Timers", "View the next extension vote and extend the hard round end time.", VERB_CATEGORY_ADMIN)
	invoking.holder.open_admin_panel(/datum/admin_panel/round_timers)

/datum/admin_panel/round_timers
	name = "Round Timers"
	tgui_interface = "AdminRoundTimers"

/datum/admin_panel/round_timers/ui_data(mob/user, datum/tgui/ui)
	. = ..()
	SStransfer.update_paused_vote()
	var/time_passed = STATION_TIME_PASSED()
	.["roundStarted"] = SSticker.HasRoundStarted()
	// The hard end takes priority over votes, so a vote due at or after it will not be held.
	.["voteBeforeEnd"] = SStransfer.timerbuffer < SStransfer.shift_hard_end
	.["votePaused"] = SStransfer.vote_paused
	// SStransfer starts the vote a minute ahead of its stored time, so report when it will actually happen.
	.["secondsToVote"] = max(0, round((SStransfer.timerbuffer - 1 MINUTE - time_passed) / 10))
	// The shuttle is called a minute before this; the UI has a hint saying so.
	.["secondsToEnd"] = max(0, round((SStransfer.shift_hard_end - time_passed) / 10))

/datum/admin_panel/round_timers/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state, datum/event_args/actor/actor)
	. = ..()
	if(.)
		return
	switch(action)
		if("extend")
			var/minutes = text2num("[params["minutes"]]")
			if(!(minutes in list(5, 10, 60)))
				return TRUE
			SStransfer.shift_hard_end += minutes MINUTES
			log_and_message_admins("extended the hard round end time by [minutes] minutes.", usr)
			return TRUE
		if("pauseVote")
			if(SStransfer.set_vote_paused(TRUE))
				log_and_message_admins("paused the next round extension vote.", usr)
			return TRUE
		if("resumeVote")
			if(SStransfer.set_vote_paused(FALSE))
				log_and_message_admins("resumed the next round extension vote.", usr)
			return TRUE

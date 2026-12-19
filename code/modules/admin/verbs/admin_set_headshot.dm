/// Image hosts known to not display properly in the character profile.
/// Matches the domain and all of its subdomains (e.g. "imgur.com" also matches "i.imgur.com").
GLOBAL_LIST_INIT(problematic_reference_hosts, list(
	"imgur.com",
	"discordapp.com",
	// todo: fill out with other known problematic hosts
))

/// Returns the matching entry of GLOB.problematic_reference_hosts for the given URL, or null if none match.
/proc/get_problematic_reference_host(url)
	if(!url)
		return null
	var/host = lowertext(trim(url))
	var/scheme_end = findtext(host, "://")
	if(scheme_end)
		host = copytext(host, scheme_end + 3)
	var/path_start = findtext(host, "/")
	if(path_start)
		host = copytext(host, 1, path_start)
	var/port_start = findtext(host, ":")
	if(port_start)
		host = copytext(host, 1, port_start)
	for(var/bad_host in GLOB.problematic_reference_hosts)
		if(host == bad_host)
			return bad_host
		var/suffix = ".[bad_host]"
		var/suffix_start = length(host) - length(suffix) + 1
		if(suffix_start > 1 && copytext(host, suffix_start) == suffix)
			return bad_host
	return null

/client/proc/set_headshot_for_user()
	set category = "Admin"
	set name = "Set Headshot / Full Reference For User"

	if(!check_rights(R_ADMIN))
		return

	var/their_ckey = input(src, "Enter the player's ckey", "Reference Selection") as text|null
	if(isnull(their_ckey))
		return
	var/datum/preferences/their_prefs = SScharacters.fetch_preferences_datum(their_ckey, TRUE)
	if(isnull(their_prefs))
		to_chat(src, SPAN_WARNING("[their_ckey] does not exist."))
		return
	//! WARNING WARNING FUCKING WARNING DIRECT SAVEFILE MANIPULATIONS DO NOT TOUCH THIS UNLESS YOU KNOW WHAT YOU ARE DOING
	//  todo: /datum/character so we don't do this atrocious shit WHEN
	if(isnull(their_prefs.path))
		to_chat(src, SPAN_DANGER("[their_ckey] doesn't have a valid path?? how??"))
		return
	var/savefile/their_savefile = new(their_prefs.path)
	var/list/loaded_characters = list()
	for(var/i in 1 to config_legacy.character_slots)
		their_savefile.cd = "/character[i]"
		var/iter_name
		their_savefile["real_name"] >> iter_name
		if(isnull(iter_name))
			continue
		var/orig = iter_name
		if(!isnull(loaded_characters[iter_name]))
			var/what_the_heck = 1
			do
				iter_name = "[orig] (#[what_the_heck++])"
			while(!isnull(loaded_characters[iter_name]))
		if(i == their_prefs.default_slot)
			iter_name += " (Current)"
		loaded_characters[iter_name] = list(i, orig)
	loaded_characters = tim_sort(loaded_characters, /proc/cmp_text_asc)
	var/chosen_character = input(src, "Choose the character to edit", "Reference Selection") as null|anything in loaded_characters
	if(isnull(chosen_character))
		return
	var/chosen_slot = loaded_characters[chosen_character][1]
	their_savefile.cd = "/character[chosen_slot]"
	var/chosen_original_name = loaded_characters[chosen_character][2]
	var/input_headshot = input(src, "Enter the URL for the headshot image. (Cancel to skip, empty string to remove)", "Reference Selection") as text|null
	var/input_fullref = input(src, "Enter the URL for the full reference image. (Cancel to skip, empty string to remove)", "Reference Selection") as text|null
	to_chat(src, SPAN_BOLDNOTICE("Setting references for [their_ckey] slot [chosen_slot] ([chosen_original_name]) to \
		[isnull(input_headshot)? "UNCHANGED" : (input_headshot || "EMPTY")] and [isnull(input_fullref)? "UNCHANGED" : (input_fullref || "EMPTY")]"))
	var/bad_headshot_host = get_problematic_reference_host(input_headshot)
	if(bad_headshot_host)
		to_chat(src, SPAN_BOLDWARNING("Warning: the headshot URL uses [bad_headshot_host], an image host known to have issues displaying in the character profile.\nThe following Hosts tend to work fine: https://freeimage.host/, https://imgbb.com/, or https://imgchest.com/ \nYou can still set it, but it will likely not show up."))
	var/bad_fullref_host = get_problematic_reference_host(input_fullref)
	if(bad_fullref_host)
		to_chat(src, SPAN_BOLDWARNING("Warning: the full reference URL uses [bad_fullref_host], an image host known to have issues displaying in the character profile.\nThe following Hosts tend to work fine: https://freeimage.host/, https://imgbb.com/, or https://imgchest.com/ \nYou can still set it, but it will likely not show up."))
	if(alert(src, "Confirm?", "Selection", "Yes", "No") == "No")
		return
	if(!isnull(input_headshot))
		their_savefile["Headshot_URL"] << input_headshot
		if(their_prefs.default_slot == chosen_slot)
			their_prefs.headshot_url = input_headshot
	if(!isnull(input_fullref))
		their_savefile["Full_Ref_URL"] << input_fullref
		if(their_prefs.default_slot == chosen_slot)
			their_prefs.full_ref_url = input_fullref
	log_and_message_admins("[key_name(src)] set [their_ckey]'s references for [chosen_original_name] (slot [chosen_slot]) to \
		[isnull(input_headshot)? "UNCHANGED" : (input_headshot || "EMPTY")] and [isnull(input_fullref)? "UNCHANGED" : (input_fullref || "EMPTY")]")
	var/client/theyre_here = GLOB.directory[their_ckey]
	if(!isnull(theyre_here))
		to_chat(theyre_here, SPAN_BOLDNOTICE("[chosen_character]'s image references have been edited by an admin."))
		var/mob/their_mob = theyre_here?.mob
		if(!isnull(their_mob) && (their_mob.real_name == chosen_original_name) && isliving(their_mob))
			var/mob/living/casted = their_mob
			if(!isnull(input_headshot))
				casted.headshot_url = input_headshot
			if(!isnull(input_fullref))
				casted.fullref_url = input_fullref
			casted.profile?.update_static_data()

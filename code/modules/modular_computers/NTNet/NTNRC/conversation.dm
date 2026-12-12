var/global/ntnrc_uid = 0

/datum/ntnet_conversation/
	var/id = null
	var/title = "Untitled Conversation"
	var/datum/computer_file/program/chatclient/operator // "Administrator" of this channel. Creator starts as channel's operator,
	var/list/messages = list()
	var/list/clients = list()
	var/list/muted_clients = list()
	var/password

/datum/ntnet_conversation/New()
	id = ntnrc_uid
	ntnrc_uid++
	if(ntnet_global)
		ntnet_global.chat_channels.Add(src)
	..()

/datum/ntnet_conversation/Destroy()
	if(ntnet_global)
		ntnet_global.chat_channels.Remove(src)
	..()

/datum/ntnet_conversation/proc/add_message(var/message, var/username)
	var/formatted_message = "[stationtime2text()] [username]: [message]"
	messages.Add(formatted_message)
	check_for_pings(message, formatted_message)
	trim_message_list()

/datum/ntnet_conversation/proc/add_status_message(var/message)
	messages.Add("[stationtime2text()] -!- [message]")
	trim_message_list()

/datum/ntnet_conversation/proc/trim_message_list()
	if(messages.len <= 50)
		return
	messages.Cut(1, (messages.len-49))

/datum/ntnet_conversation/proc/add_client(var/datum/computer_file/program/chatclient/C)
	if(!istype(C))
		return
	clients.Add(C)
	add_status_message("[C.username] has joined the channel.")
	// No operator, so we assume the channel was empty. Assign this user as operator.
	if(!operator)
		changeop(C)

/datum/ntnet_conversation/proc/remove_client(var/datum/computer_file/program/chatclient/C)
	if(!istype(C) || !(C in clients))
		return
	clients.Remove(C)
	add_status_message("[C.username] has left the channel.")

	// Channel operator left, pick new operator
	if(C == operator)
		operator = null
		if(clients.len)
			var/datum/computer_file/program/chatclient/newop = pick(clients)
			changeop(newop)


/datum/ntnet_conversation/proc/changeop(var/datum/computer_file/program/chatclient/newop)
	if(istype(newop))
		operator = newop
		add_status_message("Channel operator status transferred to [newop.username].")

/datum/ntnet_conversation/proc/change_title(var/newtitle, var/datum/computer_file/program/chatclient/client)
	if(operator != client)
		return 0 // Not Authorised

	add_status_message("[client.username] has changed channel title from [title] to [newtitle]")
	title = newtitle

/datum/ntnet_conversation/proc/mute_client(var/datum/computer_file/program/chatclient/C)
	if(!istype(C) || C == operator) // can't mute an admin
		return
	muted_clients.Add(C)
	add_status_message("[C.username] has been muted.")

/datum/ntnet_conversation/proc/unmute_client(var/datum/computer_file/program/chatclient/C)
	if(!istype(C) || !(C in muted_clients))
		return
	muted_clients.Remove(C)
	add_status_message("[C.username] has been unmuted.")

/datum/ntnet_conversation/proc/check_for_pings(var/message, var/formatted_message)
	if(!istext(message))
		return
	var/clean_message = reject_bad_text(message)
	var/list/receivers = list()
	var/static/regex/match_ping = regex(@"(?:\A|[^\w])@(\w+)", "g")
	while(match_ping.Find(clean_message))
		receivers += match_ping.group[1]
	if(!receivers.len)
		return
	for(var/datum/computer_file/program/chatclient/C in clients)
		if(C.username in receivers)
			C.push_notify(formatted_message)

/datum/ntnet_conversation/proc/ping_client(var/datum/computer_file/program/chatclient/C, var/sender_username)
	if(!istype(C))
		return
	add_message("@[C.username]", sender_username)

/obj/item/integrated_electronics/analyzer
	name = "circuit analyzer"
	desc = "This tool can scan an assembly and generate code necessary to recreate it in a circuit printer."
	icon = 'icons/obj/integrated_electronics/electronic_tools.dmi'
	icon_state = "analyzer"
	w_class = WEIGHT_CLASS_SMALL
	belt_storage_class = BELT_CLASS_SMALL
	var/obj/item/card/data/card

/obj/item/integrated_electronics/analyzer/attackby(var/obj/item/O, var/mob/user)
	if(!(istype(O,/obj/item/card/data)))
		return
	if(card)
		to_chat(user, SPAN_WARNING("\The [O] already has a disk loaded."))
		return
	card = O
	user.attempt_insert_item_for_installation(O,src)
	return

/obj/item/integrated_electronics/analyzer/attack_self(mob/user, datum/event_args/actor/actor)
	if(card)
		user.put_in_hands_or_drop(card)
		card = null
		to_chat(user, SPAN_WARNING("You pull the card out of the [src]."))
	return

/obj/item/integrated_electronics/analyzer/attack_hand(mob/user, datum/event_args/actor/actor)
	if(card)
		user.put_in_hands_or_drop(card)
		card = null
		to_chat(user, SPAN_WARNING("You pull the card out of the [src]."))
	return

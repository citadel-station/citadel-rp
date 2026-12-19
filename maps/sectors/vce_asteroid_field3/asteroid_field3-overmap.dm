/obj/overmap/entity/visitable/sector/asteroid_field3
	name = "VCE S1AF2 Asteroid field Gamma"
	desc = "A mundane asteroid field perfect for mining."
	scanner_desc = @{"[b][i]Stellar Body[/b][/i]: Asteroid field Gamma
[b]Class[/b]: Level 2 Asteroid Field
[b]Habitability[/b]: Impossible
[b]Population[/b]: N/A
[b]Controlling Goverment[/b]: N/A
[b]Relationship with NT[/b]: N/A
[b]Relevant Contacts[/b]: Large carp bank located.
[b]Ores detection[/b]: Majority  of Copper / Coal / Marble / Lead.
[b]Notes[/b]: May be used for low level mining."}
	icon_state = "debrisfield"
	color = "#2522da"
	known = FALSE
	in_space = 1


/obj/effect/step_trigger/teleporter/asteroid_field3_loop/north/Initialize(mapload)
	. = ..()
	teleport_x = x
	teleport_y = 2
	teleport_z = z

/obj/effect/step_trigger/teleporter/asteroid_field3_loop/south/Initialize(mapload)
	. = ..()
	teleport_x = x
	teleport_y = world.maxy - 1
	teleport_z = z

/obj/effect/step_trigger/teleporter/asteroid_field3_loop/west/Initialize(mapload)
	. = ..()
	teleport_x = world.maxx - 1
	teleport_y = y
	teleport_z = z

/obj/effect/step_trigger/teleporter/asteroid_field3_loop/east/Initialize(mapload)
	. = ..()
	teleport_x = 2
	teleport_y = y
	teleport_z = z

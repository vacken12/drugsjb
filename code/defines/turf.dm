/turf
	icon = 'icons/turf/floors.dmi'
	var/wet = 0
	var/image/wet_overlay = null
	var/list/shown_by = list()
	var/blocks_air = 0
	level = 1.0

/turf/unsimulated
	name = "command"

/turf/unsimulated/floor
	name = "floor"
	icon = 'icons/turf/floors.dmi'
	icon_state = "Floor3"

/turf/unsimulated/void
	icon = 'icons/turf/JB1.dmi'
	icon_state = "wall"
	opacity = 1
	density = 1
	name = ""
	mouse_opacity = 0
	dynamic_lighting = 0

/turf/unsimulated/void/gothrough
	opacity = 0
	density = 0

/turf/unsimulated/wall
	name = "wall"
	icon = 'icons/turf/JB1.dmi'
	icon_state = "riveted"
	desc = "Cold, unmoving, flat."
	opacity = 1
	density = 1

/turf/unsimulated/wall/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(istype(W, /obj/item/weapon/pen) && src.icon_state == "wall2" && ishuman(user) && user.a_intent == "help")
		var/mob/living/carbon/human/H = user

		var/I = trim(input("You can only use 50 letters.\nUse them wisely.", "[capitalize(W.name)]", null) as text)

		if(I)
			if(length(I) > 50)
				H << "[SRED]<B>The message is too long.</B>[_S]"
				return

			if((locate(/obj) in src))
				H << "[SRED]<B>This isn't a suitable surface to write on.</B>[_S]"
				return

			if(!do_after(H, length(I)*6))	return

			var/obj/O = new/obj/decal/cleanable/message(src)
			O.desc = I
			O.tag = I
			O.dir = pick(alldirs)
			playsound(O.loc, 'sound/jbsounds/pen_wall.ogg', 100)
			H.visible_message("[SRED][chaticon(H)] writes on [chaticon(src)].[_S]","[SBLU]You write on [chaticon(src)].[_S]")
			log_game("[H.ckey] wrote \"[I]\" on the wall (X.Y.Z: [H.x].[H.y].[H.z])")
			return
		return
	..()

/obj/decal/cleanable/message
	name = "message"
	icon = 'icons/effects/tile_effects.dmi'
	icon_state = "message"
	anchored = 1.0
	layer = 3.5
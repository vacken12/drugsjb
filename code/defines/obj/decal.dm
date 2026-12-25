var/blood_icon_file = 'icons/effects/blood.dmi'

/obj/decal/cleanable
	var/list/random_icon_states = list()

/obj/decal/cleanable/blood
	name = "blood"
	desc = "What's inside all of us is on the outside."
	density = 0
	anchored = 1
	layer = 2
	icon = 'icons/effects/blood.dmi'
	icon_state = "floor1"
	random_icon_states = list("floor1", "floor2", "floor3", "floor4", "floor5", "floor6", "floor7")
	var/datum/disease/virus = null
	var/write = 32
	blood_DNA = null
	New()
		if(istype(src.loc,/turf/unsimulated/floor/pool))
			del(src)
			return
		..()
		if(istype(src,/obj/decal/cleanable/blood/tracks))	return
		animate(src, color="#A0A0A0", time= 1200, easing = SINE_EASING)
		spawn(1200)	src.name = "dried blood"
		icon = blood_icon_file
		filters = filter(type="drop_shadow", size=1, x=0, y=0, color= (icon=='icons/effects/blood.dmi' ? "#FF000099" : "#7D007D99") )
		if(icon == 'icons/effects/blood_pink.dmi')	desc = "It's hot pink."
		return

	attack_hand(mob/user)
		if(ishuman(user) && !istype(src,/obj/decal/cleanable/blood/tracks))
			if(src.name == "dried blood")
				user << "[SRED]<I>The blood is dry.</I>[_S]"
				return
			if(!write)
				user << "[SRED]<I>There's not enough wet blood left.</I>[_S]"
				return
			var/mob/living/carbon/human/H = user
			var/obj/item/clothing/gloves/blood/B

			if(H.hand)
				if(istype(H.l_glove,/obj/item/clothing/gloves/blood))	B = H.l_glove
				else
					H.visible_message("[SRED]<I>[chaticon(H)] puts [his(H)] left hand in the [chaticon(src,1)].</I>[_S]",
									"[SBLU]You put your left hand in the [chaticon(src)].[_S]")
					H.equip_if_possible(new /obj/item/clothing/gloves/blood(H), slot_l_glove)
					write -= 16
			else
				if(istype(H.r_glove,/obj/item/clothing/gloves/blood))	B = H.r_glove
				else
					H.visible_message("[SRED]<I>[chaticon(H)] puts [his(H)] right hand in the [chaticon(src,1)].</I>[_S]",
									"[SBLU]You put your right hand in the [chaticon(src)].[_S]")
					H.equip_if_possible(new /obj/item/clothing/gloves/blood(H), slot_r_glove)
					write -= 16

			if(B)
				H.visible_message("[SRED]<I>[chaticon(H)] smears [chaticon(src,1)] on [his(H)] hand.</I>[_S]")
				B.write += min(16,write)
				write -= min(16,write)
		..()

/obj/decal/cleanable/blood/splatter
	random_icon_states = list("gibbl1", "gibbl2", "gibbl3", "gibbl4", "gibbl5")

/obj/decal/cleanable/blood/gibs
	name = "gibs"
	desc = "Grisly..."
	density = 0
	anchored = 0
	layer = 2
	icon = 'icons/effects/blood.dmi'
	icon_state = "gibbl5"
	random_icon_states = list("gib1", "gib2", "gib3", "gib4", "gib5", "gib6")

/obj/decal/cleanable/blood/gibs/body/random_icon_states = list("gibhead", "gibtorso")
/obj/decal/cleanable/blood/gibs/limb/random_icon_states = list("gibleg", "gibarm")
/obj/decal/cleanable/blood/gibs/core/random_icon_states = list("gibmid1", "gibmid2", "gibmid3")

/obj/decal/cleanable/molten_item
	name = "ashes"
	desc = "From dust you came, to dust you'll return."
	density = 0
	anchored = 1
	layer = 3
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "ash"
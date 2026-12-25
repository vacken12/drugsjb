/obj/stool/kitchenspike
	name = "meat hook"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "meathook"
	anchored = 1
	density = 1
	filters = filter(type="drop_shadow", size=1, x=0)

/obj/stool/kitchenspike/attackby(obj/item/weapon/grab/G as obj, mob/user as mob)
	if (!ticker)
		user << "You can't buckle anyone in before the game starts."
		return
	if (!ismob(user) || get_dist(src, user) > 1 || user.restrained() || usr.stat || !isgrab(G))	return
	if (src.buckled)	return

	playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1)
	src.visible_message("[SRED]<I>[chaticon(user)] starts putting [chaticon(G.affecting)] on [chaticon(src)]!</I>[_S]")
	if(!do_after(user, 100))	return
	G.affecting.anchored = 1
	G.affecting.loc = src.loc
	G.affecting.buckled = src
	src.buckled = G.affecting
	src.visible_message("[SRED]<I>[chaticon(user)] forces [chaticon(G.affecting)] onto [chaticon(src)]!</I>[_S]")
	playsound(src.loc, 'sound/jbsounds/meathook_puton.ogg', 80)
	if(ishuman(G.affecting))
		var/mob/living/carbon/human/H = G.affecting
		if(H.organs["chest"])
			var/datum/organ/external/C = H.organs["chest"]
			C.take_damage(rand(20,25), 5)
			C.bleed(30)
			H.UpdateDamageIcon()
			H.updatehealth()
		..()
	del(G)

/obj/stool/kitchenspike/attack_hand(mob/user as mob)
	if (src.buckled && user != src.buckled)
		playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1)
		src.visible_message("[SBLU]<I>[chaticon(user)] starts taking [chaticon(src.buckled)] out of [chaticon(src)].</I>[_S]")

		if(!do_after(user, 160))	return

		playsound(src.loc, 'sound/jbsounds/meathook_remove.ogg', 80)
		user.visible_message("[SBLU][chaticon(user)] takes [chaticon(src.buckled)] out of [chaticon(src)].[_S]")
		src.buckled.anchored = 0
		src.buckled.buckled = null
		src.buckled.Weaken(5)
		src.buckled = null
		return
	..()

/obj/stool/kitchenspike/Del()
	if (ismob(src.buckled))	src.buckled.buckled = null
	..()
	return
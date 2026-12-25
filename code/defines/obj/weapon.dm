/obj/item/weapon
	name = "weapon"

/obj/item/weapon/ammo
	name = "ammo"
	icon = 'icons/obj/ammo.dmi'
	var/amount_left = 0.0
	flags = FPRINT | TABLEPASS
	item_state = "syringe_kit"
	w_class = 1.0
	throw_speed = 4
	throw_range = 20

/obj/item/weapon/bikehorn
	name = "bike horn"
	desc = "Why is this even in the school?"
	icon = 'icons/obj/items.dmi'
	icon_state = "bike_horn"
	var/spam_flag = 0
	hitsound = list('sound/effects/bikehorn.ogg')
	dropsound = list('sound/effects/bikehorn.ogg')

	w_class = 1.0
	throwforce = 0.0

/obj/item/weapon/card
	name = "identification card"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "idcard"
	item_state = "paper"
	desc = "The face staring back at you is now hardly recognizable."
	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')
	var/registered = null
	var/assignment = null

	w_class = 1.0
	throwforce = 2.0

/obj/item/weapon/card/attack_self(mob/user as mob)
	user.visible_message("[chaticon(user)] shows you: \icon[src] [name]")
	return

/obj/item/weapon/dummy
	name = "dummy"
	invisibility = 101.0
	anchored = 1.0
	flags = 2.0

/obj/item/weapon/grab
	name = "grab"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "grabbed"
	var/obj/screen/grab/hud1 = null
	var/mob/affecting = null
	var/mob/assailant = null
	var/state = 1.0
	var/killing = 0.0
	var/allow_upgrade = 1.0
	var/last_suffocate = 1.0
	layer = 21
	item_state = "nothing"
	w_class = 5.0

/obj/item/weapon/gun
	name = "gun"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "revolver"
	item_state = "gun"
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')
	flags =  FPRINT | TABLEPASS | USEDELAY

	w_class = 2.0

/obj/item/weapon/handcuffs
	name = "handcuffs"
	icon = 'icons/obj/items.dmi'
	icon_state = "handcuff"
	desc = "Gives a new meaning to bound by law."
	hitsound = list('sound/jbsounds/atk_soft2.ogg','sound/jbsounds/atk_soft3.ogg','sound/jbsounds/atk_soft4.ogg')
	flags = FPRINT | TABLEPASS | ONBELT
	var/difficulty = 70

	w_class = 2.0

/obj/item/weapon/pen
	name = "pen"
	desc = "Definitely not mightier than the katana."
	icon = 'icons/obj/items.dmi'
	icon_state = "pen"
	hitsound = list('sound/jbsounds/atk_pen.ogg')
	dropsound = list('sound/jbsounds/drop_pen.ogg')
	flags = FPRINT | ONBELT | TABLEPASS
	slot_flags = SLOT_EARS
	var/ink_color = "#000000"

	attack_type = "NONE"
	w_class = 1.0
	force = 3.0
	throwforce = 6.0

/obj/item/weapon/pen/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M) && user.a_intent == "help" && !istype(src, /obj/item/weapon/pen/pencil) && user.zone_sel)
		var/t = user.zone_sel.selecting
		if(t in list("head","eyes","mouth"))	t = "face"

		if(!M.is_covered(t))
			var/mob/living/carbon/human/H = M

			if(H.organs_written[t] || (H.organs_written["head"] && t == "face"))
				user << "[SRED][capitalize(his(M))] <B>[parse_zone(t)]</B> already has writing on it.[_S]"
				return

			var/I = trim(input("You can only use 20 letters.\nUse them wisely.", "[M]'s [parse_zone(t)].", null) as text)
			if(I)
				if(length(I) > 20)
					H << "[SRED]<B>The message is too long.</B>[_S]"
					return

				if(!do_mob(user, H, length(I)*6))	return

				playsound(H.loc, 'sound/jbsounds/pen_wall.ogg', 100)
				H.organs_written[(t == "face" ? "head" : t)] = I
				user.visible_message("[chaticon(usr)] writes on [user == M ? his(H) : chaticon(H) + "'s"] <B>[parse_zone(t)]</B>.")

		else
			if(user == M)	user << "[SMAG]My <B>[parse_zone(t)]</B> is covered.[_S]"
			else			user << "[SRED][capitalize(his(M))] <B>[parse_zone(t)]</B> is covered.[_S]"
		return
	..()

/obj/item/weapon/pen/sleepypen
	desc = "Definitely mightier than the katana."
	flags = FPRINT | ONBELT | TABLEPASS | OPENCONTAINER

/obj/item/weapon/shard
	name = "shard"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "shard1"
	desc = "You're glad you're not wearing geta."
	item_state = "shard-glass"
	dropsound = list('sound/effects/glass_step.ogg')
	hitsound = list('sound/jbsounds/atk_shard1.ogg','sound/jbsounds/atk_shard2.ogg','sound/jbsounds/atk_shard3.ogg')

	attack_type = "BLADE"
	w_class = 3.0
	throwforce = 9.0
	force = 4.0

/obj/item/weapon/shard/New()
	src.icon_state = pick("shard1", "shard2", "shard3")
	set_pix_x_y( rand(1, 16), rand(1, 16) )
	var/obj/F = locate(/obj/landmark/fall) in src.loc
	if(F)	F.HasEntered(src)
	return

/obj/item/weapon/shard/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/handcuffs/tape))
		if(copytext(src.icon_state,-1) == "T")
			user << "[SRED]The [chaticon(src,1)] is already wrapped with tape.[_S]"
			return
		src.icon_state += "T"
		name = "taped shard"
		user << "[SBLU]You wrap the tape around the glass shard.[_S]"
		user.drop_from_slot(I)
		del(I)
		return
	else if ( (istype(I,/obj/item/weapon/twohanded/broom) || istype(I,/obj/item/weapon/twohanded/mop) || istype(I,/obj/item/weapon/ruler)) \
	&& copytext(src.icon_state,-1) == "T")
		user.drop_from_slot(I)
		user.drop_from_slot(src)
		var/obj/S = (istype(I,/obj/item/weapon/ruler) ? new/obj/item/weapon/shiv(user.loc) : new/obj/item/weapon/twohanded/spear(user.loc))
		user << "[SBLU]You combine [chaticon(src)] and [chaticon(I)] into a [chaticon(S,1)].[_S]"
		S.attack_hand(user)
		del(I)
		del(src)
		return
	..()

/obj/item/weapon/shard/attack_self(mob/user as mob)
	if(copytext(src.icon_state,-1) == "T")
		src.name = initial(src.name)
		src.icon_state = copytext(src.icon_state, 1, -1)
		user << "[SRED]You remove the <B>tape</B> from the [chaticon(src,1)].[_S]"
		new/obj/item/weapon/handcuffs/tape(user.loc)
		return
	..()



/obj/item/weapon/shard/HasEntered(AM as mob|obj)
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		if(H.l_shoe && H.r_shoe)	return
		H << "[SRED]<B>You step in the broken glass!</B>[_S]"
		playsound(src.loc, 'sound/effects/glass_step.ogg', 50, 1)
		H.Weaken(3)
		var/datum/organ/external/affecting = H.organs[pick("l_foot", "r_foot")]
		if(affecting)	affecting.take_damage(5, 0)
		H.UpdateDamageIcon()
		H.updatehealth()
	..()

/obj/item/weapon/sheet
	name = "sheet"
	icon = 'icons/obj/items.dmi'
	var/amount = 1.0
	flags = FPRINT | TABLEPASS

	w_class = 4.0
	throw_speed = 1
	throw_range = 4
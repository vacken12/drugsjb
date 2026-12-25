/obj/incinerator
	name = "incinerator"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "incinerator0"
	desc = "Ever wonder how it felt in there?"
	density = 1
	anchored = 1
	var/open = 0
	var/operating = 0
	var/locked = 1

/obj/incinerator/attack_hand(mob/user as mob)
	if(open)
		if(user.a_intent == "help")		src.open_close(user)
		else
			if(!contents.len)
				user << "You look inside [src] and find nothing but ashes."
				return
			for(var/obj/item/I in contents)
				user.visible_message("[user] starts taking [I] out of [src].","You begin taking [I] out of [src].")
				if(!do_after(user,50))	return
				I.loc = src.loc
			for(var/mob/living/carbon/C in contents)
				user.visible_message("[user] starts taking [C] out of [src].","You begin taking [C] out of [src].")
				C << "[SRED]Someone is taking you out of [src]![_S]"
				if(!do_after(user,50))	return
				src.relaymove(C)
	else
		if(user.a_intent == "help")		src.open_close(user)
		else							src.burn(user)

/obj/incinerator/relaymove(mob/user as mob)
	if (user.stat || user.stunned || user.paralysis || user.sleeping || src.locked)	return
	if(!open)	src.open_close(user)
	user.loc = src.loc
	if (user.client)
		user.client.eye = user.client.mob
		user.client.perspective = MOB_PERSPECTIVE
	return

/obj/incinerator/proc/open_close(mob/user as mob)
	if(operating)
		user << "[SRED]It's too hot.[_S]"
		return
	if(!open && src.locked)
		user << "[SRED]It's locked.[_S]"
		return
	open = !open
	icon_state = "incinerator[open]"
	user.visible_message("[SRED][user] [open ? "opens" : "closes"] [src].[_S]","[SBLU]You [open ? "open" : "close"] [src].[_S]")
	var/soundfile = open ? 'sound/jbsounds/closet_open.ogg' : 'sound/jbsounds/incinerator_close.ogg'
	playsound(src.loc, soundfile, 60, 0)

/obj/incinerator/proc/burn(mob/user as mob)
	if(open)
		user << "[SRED]Not while it's open![_S]"
		return
	if(operating)
		user << "[SRED]It's already activated.[_S]"
		return
	if(!contents.len)
		user << "[SRED]There is nothing inside to burn![_S]"
		return

	var/burn_counter = 0
	operating = 1

	for (var/atom/A in contents)
		if (istype(A,/mob/living))
			var/mob/living/ML = A
			if(ML.client)
				var/mob/dead/observer/newmob = new/mob/dead/observer(ML)
				ML.client.mob = newmob
				newmob.client.eye = newmob
			del(ML)
			burn_counter+=5
		else
			del(A)
			burn_counter++

	src.visible_message("[SRED]You hear a roar as [src] activates.[_S]")
	for(var/I=0, I<burn_counter, I++)
		var/obj/decal/cleanable/molten_item/A = new/obj/decal/cleanable/molten_item(src.loc)
		step(A,pick(alldirs))
		playsound(src.loc, 'sound/jbsounds/incinerator_on.ogg', 75)
		var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
		S.set_up(5,0,src.loc,null)
		S.start()
		sleep(45)

	src.visible_message("[SRED][src] finishes its cremation process.[_S]")
	operating = 0

/obj/incinerator/attackby(obj/item/W as obj, mob/user as mob)
	if(istype(W,/obj/item/weapon/armblade))	return
	if(!open)
		if(istype(W,/obj/item/weapon/incineratorkey))
			locked = !locked
			user << "[SBLU]You [locked ? "" : "un"]lock [src].[_S]"
			playsound(src.loc, (locked ? 'sound/jbsounds/key1.ogg' : 'sound/jbsounds/key2.ogg'), 50, 0)
			return
		else if (locked && (istype(W,/obj/item/weapon/pliers) || istype(W,/obj/item/weapon/lockpick)|| istype(W,/obj/item/weapon/card)))
			var/chance = 0
			var/mob/living/carbon/human/H = user
			if(istype(W,/obj/item/weapon/pliers))			chance = -5
			else if(istype(W,/obj/item/weapon/lockpick))	chance = 0.5
			else if(istype(W,/obj/item/weapon/card))		chance = -15
			chance += (H.get_stat("INT")**(rand(14,18)/10)) / rand(10,14)

			if(!do_after(user, 50))	return
			if(prob(chance))
				H.visible_message("[SRED][H] unlocks [src] with [W]![_S]","[SGRN]You pick the lock with [W]![_S]")
				playsound(src.loc, 'sound/jbsounds/lockpick.ogg', 50, 0)
				locked = 0
			else
				H.visible_message("[SRED][H] fails to force the lock with [W]![_S]","[SRED]You fail to force the lock with [W].[_S]")
				playsound(src.loc, 'sound/jbsounds/key3.ogg', 50, 0)
			return
		user << "[SRED]Open it first![_S]"
		return

	if (isgrab(W))
		var/obj/item/weapon/grab/G = W
		if (ishuman(G.affecting))
			user.visible_message("[SRED][user] starts stuffing [G.affecting] into [src]![_S]")
			if(!do_after(user,100))	return
			if(G.affecting)
				playsound(src.loc, 'sound/jbsounds/pickup.ogg', 40, 1)
				user.visible_message("[SRED][user] stuffs [G.affecting] into [src]![_S]")
				var/mob/M = G.affecting
				if(M.client)
					M.client.perspective = EYE_PERSPECTIVE
					M.client.eye = src
				M.loc = src
				del(G)
				return
	else
		user.u_equip(W)
		if (user.client)	user.client.screen -= W
		if (W)
			W.loc = src
			W.layer = initial(W.layer)
			user << "[SBLU]You put [W] inside [src].[_S]"
			playsound(src.loc, 'sound/jbsounds/pickup.ogg', 40, 1)

/*CULPRIT ITEM KEY*/
/obj/item/weapon/incineratorkey
	name = "incinerator key"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "key"
	desc = "Its imposing size means it could only fit one hole."
	w_class = 3.0
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')

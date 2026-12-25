/obj/item/weapon/handcuffs/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (ishuman(M) && !M.restrained())
		user.visible_message("[SGRN][chaticon(user)] is trying to put \icon[src] [src] on [chaticon(M)].[_S]")
		playsound(user.loc, 'sound/weapons/handcuffs.ogg', 30, 1, -2)
		if(!do_mob(user, M, (difficulty <= 30 ? 30 : difficulty ) ))	return
		if(!user || !M)		return
		if(M.restrained())	return
		M.drop_from_slot(M.r_hand)
		M.drop_from_slot(M.l_hand)
		user.drop_item()
		M.handcuffed = src
		src.loc = M
		M.update_clothing()
	return

/obj/item/weapon/flashlight
	name = "flashlight"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "flight0"
	desc = "A hand-held emergency light."
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg')
	flags = FPRINT | ONBELT | TABLEPASS
	var/on = 0
	var/brightness_on = 4
	var/range_on = 3

	w_class = 2
	throwforce = 0.0

/obj/item/weapon/flashlight/attack_self(mob/user)
	if(!isturf(user.loc))	return 0 //To prevent some lighting anomalities.
	on = !on
	playsound(user.loc, (on ? 'sound/jbsounds/flashlight_on.ogg' : 'sound/jbsounds/flashlight_off.ogg'),  75)
	update_brightness(user)
	user.update_clothing()

/obj/item/weapon/flashlight/pickup(mob/user)
	..()
	spawn()	update_brightness(user)

/obj/item/weapon/flashlight/proc/update_brightness(var/mob/user = null)
	icon_state = "flight[on]"
	if(on)
		set_light(brightness_on, range_on)
		processing_items.Add(src)
	else
		set_light(0)
		processing_items.Remove(src)

/obj/item/weapon/flashlight/dropped(mob/user)
	if(on && (istype(src.loc, /obj/item/weapon/storage) || istype(src.loc, /obj/container)) )
		on = 0
		update_brightness()

/obj/item/weapon/flashlight/process()
	if(on)
		src.brightness_on = max(1.5, src.brightness_on - 0.0125)
		src.range_on = max(1.5, src.range_on - 0.0125)
		if(src.brightness_on == 1.5 && src.range_on == 1.5)	processing_items.Remove(src)
		set_light(brightness_on, range_on)
	else	processing_items.Remove(src)


/obj/item/weapon/extinguisher
	name = "fire extinguisher"
	desc = "In case of emergency, break skull."
	icon = 'icons/obj/items.dmi'
	icon_state = "fire_extinguisher0"
	item_state = "fire_extinguisher"
	hitsound = list('sound/weapons/smash.ogg')
	dropsound = list('sound/jbsounds/drop_big.ogg')
	flags = FPRINT | USEDELAY | TABLEPASS
	var/last_use = 1.0
	var/safety = 1

	attack_type = "BLUNT"
	w_class = 4.0
	throwforce = 10
	throw_speed = 3
	throw_range = 5
	force = 6.0

/obj/item/weapon/extinguisher/New()
	..()
	var/datum/reagents/R = new/datum/reagents(50)
	reagents = R
	R.my_atom = src
	R.add_reagent("water", 30)

/obj/item/weapon/extinguisher/examine()
	if(..())
		usr << "<I>Contains [src.reagents.total_volume] mL left.</I>"
		return 1

/obj/item/weapon/extinguisher/afterattack(atom/target, mob/user , flag)
	if (!safety)
		if (src.reagents.total_volume < 1)
			return

		if (world.time < src.last_use + 20)
			return

		src.last_use = world.time

		playsound(src.loc, 'sound/effects/spray.ogg', 75, 1, -3)

		var/direction = get_dir(src,target)

		var/turf/T = get_turf(target)
		var/turf/T1 = get_step(T,turn(direction, 90))
		var/turf/T2 = get_step(T,turn(direction, -90))

		var/list/the_targets = list(T,T1,T2)

		for(var/a=0, a<5, a++)
			spawn(0)
				var/obj/effects/water/W = new /obj/effects/water( get_turf(src) )
				var/turf/my_target = pick(the_targets)
				var/datum/reagents/R = new/datum/reagents(5)
				if(!W) return
				W.reagents = R
				R.my_atom = W
				if(!W || !src) return
				src.reagents.trans_to(W,1)
				for(var/b=0, b<5, b++)
					step_towards(W,my_target)
					if(!W) return
					W.reagents.reaction(get_turf(W))
					for(var/atom/atm in get_turf(W))
						if(!W) return
						W.reagents.reaction(atm)
					if(W.loc == my_target) break
					sleep(2)
	else
		return ..()
	return

/obj/item/weapon/extinguisher/attack_self(mob/user as mob)
	if (safety)
		src.icon_state = "fire_extinguisher1"
		src.desc = "The safety is off."
		user << "The safety is off."
		safety = 0
	else
		src.icon_state = "fire_extinguisher0"
		src.desc = "The safety is on."
		user << "The safety is on."
		safety = 1
	return

/obj/item/weapon/pen/sleepypen/New()
	var/datum/reagents/R = new/datum/reagents(300)
	reagents = R
	R.my_atom = src
	R.add_reagent("stoxin", 100)
	R.add_reagent("impedrezene", 100)
	R.add_reagent("cryptobiolin", 100)
	..()
	return

/obj/item/weapon/pen/sleepypen/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (!ismob(M))	return
	if (reagents.total_volume)
		user << "[SRED]You stab [M] with the pen.[_S]"
		M << "[SRED]You feel a tiny prick![_S]"
		if(M.reagents) reagents.trans_to(M, 150)
	return

/mob/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if (locate(/obj/item/weapon/grab, src))
		var/mob/safe = null
		if (isgrab(src.l_hand))
			var/obj/item/weapon/grab/G = src.l_hand
			if ((G.state == 3 && get_dir(src, user) == src.dir))
				safe = G.affecting
		if (isgrab(src.r_hand))
			var/obj/item/weapon/grab/G = src.r_hand
			if ((G.state == 3 && get_dir(src, user) == src.dir))
				safe = G.affecting
		if (safe)	return safe.attackby(W, user)
	spawn(0)	W.attack(src, user, params=params)
	return


/*JB HIGH*/
/obj/item/verb/Pick_up()
	set category = null
	set src in oview(1)

	if(usr && src && ishuman(usr))	src.DblClick(usr)
	return
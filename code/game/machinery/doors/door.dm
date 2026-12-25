/obj/machinery/door
	name = "Door"
	icon = 'icons/obj/JB_door_sliding.dmi'
	icon_state = "door1"
	opacity = 1
	density = 1
	anchored = 1
	var/sliding = 1
	var/visible = 1
	var/p_open = 0
	var/operating = 0
	var/locked = 0

/obj/machinery/door/Bumped(atom/AM)
	if(p_open || operating) return
	if(ismob(AM))
		var/mob/M = AM
		if( isnoise(M) || (istype(M,/mob/ao_oni) && M.invisibility == INVISIBILITY_AO_ONI) )
			M.loc = src.loc
			if(isarea(src.loc))	src.loc.Entered(M)
			return
		if(world.timeofday - AM.last_bumped <= 5) return
		if(M.client && !M:handcuffed && !M.lying) attack_hand(M)

/obj/machinery/door/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover, /obj/beam))
		return !opacity
	return !density

/obj/machinery/door/attack_hand(mob/user as mob)
	return src.attackby(user, user)

/obj/machinery/door/proc/requiresID()
	return 1

/obj/machinery/door/attackby(obj/item/I as obj, mob/user as mob)
	if (src.operating)	return
	if (!src.requiresID())	user = null
	if (density)	open()
	else			close()
	return

/obj/machinery/door/proc/update_icon()
	if(density)
		icon_state = "door1"
	else
		icon_state = "door0"
	return

/obj/machinery/door/proc/anim8(animation)
	switch(animation)
		if("opening")
			if(p_open)
				flick("o_doorc0", src)
			else
				flick("doorc0", src)
		if("closing")
			if(p_open)
				flick("o_doorc1", src)
			else
				flick("doorc1", src)
		if("deny")
			flick("door_deny", src)
	return

/obj/machinery/door/proc/open()
	if(!density)			return 1
	if(src.operating == 1)	return
	if(!ticker)				return 0
	if(!src.operating)	src.operating = 1

	var/obj/decal/tape_door/tape_on_door = locate(/obj/decal/tape_door) in src.loc
	if(tape_on_door)
		//play rip sound
		tape_on_door.icon_state = "tape_broken"

	var/sound_id = (!sliding) ? 'sound/jbsounds/door_open.ogg' : 'sound/jbsounds/door_sliding.ogg'
	if(istype(src,/obj/machinery/door/unpowered/freezer))	sound_id ='sound/jbsounds/door_open_freezer.ogg'
	playsound(src.loc, sound_id, 50, 0)
	anim8("opening")
	sleep(10)
	src.density = 0
	update_icon()

	set_opacity(0)

	for(var/mob/M in view(1,src))	if(M.machine == src)	M.machine = null

	if(operating == 1)	src.operating = 0

	return 1

/obj/machinery/door/proc/close()
	if(density)			return 1
	if (src.operating)	return
	src.operating = 1

	var/sound_id = (!sliding) ? 'sound/jbsounds/door_open.ogg' : 'sound/jbsounds/door_sliding.ogg'
	if(istype(src,/obj/machinery/door/unpowered/freezer))	sound_id ='sound/jbsounds/door_open_freezer.ogg'
	playsound(src.loc, sound_id, 50, 0)
	anim8("closing")
	src.density = 1
	sleep(10)
	update_icon()
	if(operating == 1)	operating = 0
	set_opacity(1)
	if(sound_id == 'sound/jbsounds/door_open_freezer.ogg')	playsound(src.loc, 'sound/jbsounds/door_close_freezer.ogg', 50, 0)
	else if(sound_id == 'sound/jbsounds/door_open.ogg')		playsound(src.loc, 'sound/jbsounds/door_close.ogg', 50, 0)

/obj/machinery/door/hear_talk(mob/M as mob, text)
	if(!istype(M) || !text)	return

	for(var/mob/mo in view(2, src))
		var/full_range = (mo.machine == src ? 7 : 5)
		var/falloff = (mo.machine == src ? 5 : 15)

		if( get_dist(mo, M) > full_range || (mo in viewers(M)) )	continue
		var/D = 100 - ( (get_dist(M, mo)) * falloff)
		var/T = replacetext(text, "&#39;", null)
		mo.show_message("<I><B>\icon[src] From behind [src]...</B> \"[stars(T, D)]\"</I>", 2)
	return

/obj/machinery/door/unpowered/scr
	icon = 'icons/obj/JB_door_racist.dmi'

/obj/machinery/door/unpowered/normal
	icon = 'icons/obj/JB_door_normal.dmi'
	sliding = 0
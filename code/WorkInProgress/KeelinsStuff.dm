/proc/do_mob(var/mob/user , var/mob/target, var/time = 30) //This is quite an ugly solution but i refuse to use the old request system.
	if(!user || !target) return 0

	if(user.has_progbar)
		user << "[SRED]<B>Finish doing what you were already doing first.</B>[_S]"
		return

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		time = max(time / 2.5, time / (H.get_stat("HEC") / 10))

	var/delayfraction = round(time/10)
	var/user_loc = user.loc
	var/target_loc = target.loc
	var/holding = user.equipped()
	var/image/progbar

	for (var/i = 1 to 20)
		if(user && user.client)
			if(!progbar)
				user.has_progbar = 1
				progbar = image('icons/effects/JB_progress_bar.dmi', user, i, 10)
				progbar.pixel_y = 24
			progbar.icon_state = "[i]"
			user.client.images |= progbar
		sleep(delayfraction/2)

		if(!user || user.loc != user_loc || target.loc != target_loc || user.equipped() != holding || user.stat || user.stunned || \
		user.paralysis || user.weakened > 1 )	//human.dm#1358
			if(progbar)
				progbar.icon_state = "X"
				if(user)	user << sound('sound/jbsounds/progbar_x.ogg',volume=20)
				spawn(2)
					if(user && user.client)
						user.client.images -= progbar
						user.has_progbar = 0
					if(progbar) progbar.loc = null
			return 0
	if(user && user.client) user.client.images -= progbar
	if(progbar) progbar.loc = null
	user.has_progbar = 0
	return 1

/proc/do_after(var/mob/user as mob, var/delay as num)
	if(!user || isnull(user))	return 0

	if(user.has_progbar)
		user << "[SRED]<B>Finish doing what you were already doing first.</B>[_S]"
		return

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		delay = max(delay / 2.5, delay / (H.get_stat("HEC") / 10))

	var/delayfraction = round(delay/10)
	var/Location = user.loc
	var/holding = user.equipped()
	var/image/progbar
	for (var/i = 1 to 20)
		if(user && user.client)
			if(!progbar)
				user.has_progbar = 1
				progbar = image('icons/effects/JB_progress_bar.dmi', user, i, 10)
				progbar.pixel_y = 24
			progbar.icon_state = "[i]"
			//user << "delay: [delay] / delayfraction: [delayfraction] / [i]"
			user.client.images |= progbar
		sleep(delayfraction/2)

		if(!user || user.stat || user.weakened || user.stunned || !(user.loc == Location) || user.equipped() != holding)
			if(progbar)
				progbar.icon_state = "X"
				if(user)	user << sound('sound/jbsounds/progbar_x.ogg',volume=20)
				spawn(2)
					if(user && user.client)
						user.client.images -= progbar
						user.has_progbar = 0
					if(progbar) progbar.loc = null
			return 0
	if(user && user.client) user.client.images -= progbar
	if(progbar) progbar.loc = null
	user.has_progbar = 0
	return 1

/proc/hasvar(var/datum/A, var/varname)
	//Takes: Anything that could possibly have variables and a varname to check.
	//Returns: 1 if found, 0 if not.
	//Notes: Do i really need to explain this?
	if(A.vars.Find(lowertext(varname))) return 1
	else return 0

/proc/get_area_turfs(var/areatype)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all turfs in areas of that type of that type in the world.
	//Notes: Simple!

	if(!areatype) return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	var/list/turfs = new/list()
	for(var/area/N in world)
		if(istype(N, areatype))
			for(var/turf/T in N) turfs += T
	return turfs
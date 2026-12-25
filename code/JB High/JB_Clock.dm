datum/clock					//cellautomata.dm
	var/seconds = 0 		//gameticker.dm#127, 1 second = 1.2 seconds
	var/minutes = 0
	var/hours   = 18		// 6 PM
	var/hourLen = 5			// minutes
	var/finalHour  = 6		// 6 AM
	var/clock_speed= 1		// 1 second each tick, fluctuates in delirium
	var/end_round  = 0		// terminates round if 1
	var/list/end_round_targets = list()
	var/list/distrust_targets = list()

	var/l_num = 0
	var/l_ran = 6
	var/l_col = null

datum/clock/proc/tick()
	seconds+=clock_speed
	if(seconds >= 50) //50 seconds * 1.2 = 60
		seconds = 0
		minutes++
		for(var/mob/M in world)
			if(M.client)
				if(M.stat == 2 && M.icon_state != "ghost")	M.client.dead_points += (hours > 0 && hours < 4 && prob(50)) ? 2 : 1	//max 75
				else if(ishuman(M) && M.mind && M.mind.special_role == "Parasite" && M.absorbed_dna.len)
					var/mob/living/carbon/human/H = M
					H.culprit_points += H.absorbed_dna.len
			if(ishuman(M) && M.health > -50 && M.stat != 2)
				var/mob/living/carbon/human/H = M
				var/counter = 1
				for(var/A in H.organs)
					if(istype(H.organs[A], /datum/organ/external))
						var/datum/organ/external/E = H.organs[A]
						var/heal = floor(rand(4,H.get_stat("HEC"))/4)
						var/brute_heal = min(heal,E.light_bruises)+(E.bandages ? rand(2,6) : 0)
						var/burn_heal = min(heal,E.light_burns)+(E.bandages ? rand(2,6) : 0)
						if(counter > 5 || (!brute_heal && !burn_heal) || (!E.brute_dam && !E.burn_dam))	continue

						if(E.heal_damage(brute_heal, burn_heal))	H.UpdateDamageIcon()
						else											H.UpdateDamage()
						H.updatehealth()
						counter++


		if(hours == 18)
			if		(minutes == 4)	hour_lum(3)
			else if	(minutes == 3)	hour_lum(2)
		if(ticker.round_special == "Cold Winter" && prob(10))
			if(ticker.RS_mod == "lightsnow")	ticker.RS_mod = "snowstorm"
			else								ticker.RS_mod = "lightsnow"
			var/icon/I = new('icons/effects/tile_effects.dmi',ticker.RS_mod)
			for(var/area/outside/A in world)
				A.underlays = null
				A.underlays += I
		else if(ticker.round_special == "Rainy Day" && prob(rand(40,70)) && minutes < hourLen)
			for(var/area/outside/A in world)
				if(ticker && ticker.mode && ticker.mode.name == "Distrust" && A.y == 58)	continue // horrible
				A.overlays += /obj/overlay/lightning
				spawn(20)
					A.overlays -= /obj/overlay/lightning
					return
			for(var/mob/living/carbon/human/H in world)
				if(!H.sleeping && !H.paralysis && H.client && H.z > 1)	H.client << sound('sound/jbsounds/thunder1.ogg')

	if(minutes >= hourLen)
		var/sfile = 'sound/jbsounds/clock_evil.ogg'
		minutes = 0
		hours++
		hour_lum(0)

		for(var/obj/clock/C in world)	C.icon_state = "[hours]"

		var/dead_mastermind = 0.0
		if(ticker && end_round_targets.len)
			var/dead_counter = 0
			for(var/datum/mind/M in end_round_targets)
				if((M.current && (isghost(M.current) || M.current.stat == 2)) || !M.current)	dead_counter++ //dead or destroyed
			if(dead_counter == end_round_targets.len)
				if(ticker && ticker.mode.name == "Distrust")	dead_mastermind = 1

		if(ticker && ticker.mode.name == "Distrust" && hours == 4)
			for(var/mob/living/carbon/human/H in world)
				if(istype(H.neck,/obj/item/clothing/neck/collar))
					var/obj/item/clothing/neck/collar/C = H.neck
					if(C.counter < 1)	H.collar_4am()

		if(ticker && ticker.mode.name == "Distrust" && hours == 5)
			sfile = 'sound/jbsounds/roundstart_distrust.ogg'
			for(var/mob/living/carbon/human/H in world)
				if(H.flash)	flick("roundstart",H.flash)
				if(H.mind && H.mind.special_role == "Mastermind")
					if(istype(H.head,/obj/item/clothing/head/kumakuro))	H.drop_from_slot(H.head)
					continue
				if(H.neck && istype(H.neck,/obj/item/clothing/neck/collar) && !dead_mastermind)
					var/obj/item/clothing/neck/collar/C = H.neck
					if(C.counter != 1)
						H.lastattacked = null
						H.lastattacker = null
						H.collar_explode()

		if(distrust_targets.len && hours != 19 && hours != 6)
			var/dat = ""
			for(var/mob/living/carbon/human/H in distrust_targets)
				if(H.mind && H.mind.special_role == "Mastermind")	continue
				dat += "<BR>\icon[H.headicon()] <I> [H]</I>"

			for(var/mob/M in world)
				if(istype(M,/mob/new_player) || !M.client || !dat)	continue
				M << "<HR><CENTER><B><U><FONT SIZE=4 COLOR=RED>School Announcement</FONT></U></B><BR></CENTER>"
				M << "<CENTER>The Mastermind would like to congratulate the following graduates:[dat]</CENTER><HR>"
			distrust_targets.Cut()

		if(hours == finalHour)
			end_round = 1
			sfile = 'sound/jbsounds/clock_roundend.ogg'
		for(var/mob/living/carbon/human/H in world)
			if(!H.sleeping && !H.paralysis && H.client && H.z > 1)	H.client << sound(sfile, volume=65)

		for(var/mob/dead/observer/O in world)	if(O.client)	O.client << sound(sfile, volume=65)

	if(hours   >= 24)	hours = 0

	if(end_round)		ticker.current_state = 4 //GAME_STATE_FINISHED

datum/clock/proc/lighting_status(var/x, var/y, var/z)
	if(x)	l_num = x
	if(y)	l_ran = y
	if(z)	l_col = z

datum/clock/proc/hour_lum(var/roundstart=0)

	switch(roundstart)
		if(1)								lighting_status(13, 26, "#FFC067") //roundstart
		if(2)								lighting_status(12, 24, "#FF9B9B") //sunset 1
		if(3) 								lighting_status(21,210, "#030104") //sunset 2
		else  //others
			switch(hours)
				if(19)						lighting_status(21,210, "#010103")
				if(20,21,22,23,24,0,1,2,3)	lighting_status(14,140, "#010104")
				if(4)						lighting_status(12,120, "#060102")
				if(5)						lighting_status(12,120, "#100606")
				if(6)						lighting_status(14,140, "#201008")
				if(7 to 17)					lighting_status(12, 24, "#FFFFFF")

	for(var/obj/sun/S in world)	S.set_light(l_num, l_ran, l_col)


//roundstart AUTUMN: "#FFC067" (13, 26)
//			 WINTER: "#030405"
//			 SPRING: "#FFCCFF" (13, 26)
//			 SUMMER: "#FFFFFF" (13, 26)

//sunset 1   AUTUMN: "#FF9B9B" (12, 24)
//			 WINTER: "#020204"
//			 SPRING: "#96648C" (30, 300)
//			 SUMMER: "#040405" (30, 300)

//sunset 2   AUTUMN: "#030104" (21, 210)
//			 WINTER: "#010204"
//			 SPRING: "#962864" (25, 250)
//			 SUMMER: "#030305" (25, 250)

//19         AUTUMN: "#010103" (21, 210)
//			 WINTER: "#010105" (14, 140)
//			 SPRING: "#070103" (14, 140)
//			 SUMMER: "#030306" (21, 210)

//X          AUTUMN: "#010104" (14, 140)
//			 WINTER: "#000104" (14, 140)
//			 SPRING: "#020004" (10, 100)
//			 SUMMER: "#010103" (21, 210)

//4          AUTUMN: "#060102" (12, 120)
//			 WINTER: "#020003" (12, 120)
//			 SPRING: "#070103" (12, 120)
//			 SUMMER: "#040202" (18, 300)

//5          AUTUMN: "#100606" (12, 120)
//			 WINTER: "#020104" (15, 150)
//			 SPRING: "#0C0004" (12, 120)
//			 SUMMER: "#040302" (25, 250)

//6          AUTUMN: "#201008" (14, 140)
//			 WINTER: "#FFFFFF" (12, 24)
//			 SPRING: "#14020A" (14, 140)
//			 SUMMER: "#FFC067" (13, 26)


obj/sun
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "sun"
	anchored = 1.0
	density = 0.0
	opacity = 0.0
	invisibility = 100
	layer = 50
	light_power = 500
	light_range = 600

obj/sun/set_light(l_range, l_power, l_color)
	if(src.z == 4)
		l_range *= 3
		l_power *= 3
	..()

obj/clock
	anchored = 1
	icon = 'icons/obj/JB_clock.dmi'
	icon_state = "18"
	filters = filter(type="drop_shadow", size=1, x=0)

obj/clock/examine()
	if(!..())	return

	var/hour = clock.hours
	var/minute = "00"
	var/AMPM = hour > 11 ? "PM" : "AM"
	if(hour > 12)	hour -= 12
	if(hour == 0)	hour  = 12

	if		(clock.minutes >= clock.hourLen/1.3)	minute = "45"
	else if	(clock.minutes >= clock.hourLen / 2)	minute = "30"
	else if	(clock.minutes >= clock.hourLen / 4)	minute = "15"

	var/time = "[hour]:[minute]:[floor(clock.seconds*1.2)] [AMPM]"
	var/mob/living/carbon/human/H
	if(ishuman(usr))
		H = usr
		switch(H.get_stat("INT"))
			if(-INFINITY to 9)	time = "Curses! Why can't it be a digital clock!?"
			if(10 to 14)		time = "[hour]:[minute] [AMPM]"
	if(H && H.get_stat("INT") < 10)	usr << "[SMAG][time][_S]"
	else						usr << "<I>It is now</I> [SBLU]<B>[time]</B>[_S]."
	usr << sound('sound/jbsounds/clock_tick.ogg', volume=60)
	if(isturf(src.loc))	new/obj/maptexttest(time, src, 1, can_hear=list(usr))
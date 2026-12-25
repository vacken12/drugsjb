/mob/living/carbon/human/death(gibbed)
	if(src.stat == 2)	return
	if(!gibbed)
		if (src.mind && src.mind.special_role == "Parasite Hunter" && hunter_regain_consciousness())	return
		if(organs["head"])	emote("deathgasp")
		else				visible_message("<B><I>A mysterious feeling of dread overcomes you.</I></B>")
	src.stat = 2
	src.dizziness = 0
	src.jitteriness = 0
	src << sound(null,repeat=1,volume=80,channel=C_COMBAT)
	for(var/mob/living/carbon/C in view(7, src))	C.denpa_up(0.1,0.25)

	if (!gibbed)
		var/list/L = list("My time is finally up.","Better luck next time.","Was it worth it?","Nobody can hear me weep now.",\
"What's done is done.","It all returns to nothing.","I'm no longer human.","Only death cures stupidity.","Dead men tell no tales.",\
"Those who meet must part.","This is how my story ends.","I wasn't the hero after all.","Time to face what I've done.","Who will remember me?",\
"A lifetime extinguished.","A fitting demise for me.","Perhaps in another life.","Not with a bang, but a whimper.","Curtainfall.")
		src << "<HR><BR><BR><CENTER><B><I><FONT COLOR=maroon SIZE=4>[pick(L)]</FONT></I></B></CENTER><HR>"
		src << sound('sound/jbsounds/deathbell.ogg',volume=80)
		src.canmove = 0
		src.lying = 1
		var/h = src.hand
		src.hand = 0
		drop_item()
		src.hand = 1
		drop_item()
		src.hand = h
		if (isobj(src.loc))	spawn(2)	src.ghostize()
		else				src.verbs += /mob/proc/ghostize

	if(lastattacker && istype(lastattacker,/mob/ao_oni))
		var/mob/ao_oni/AO = lastattacker
		if(AO.invisibility != INVISIBILITY_AO_ONI)
			AO.cooldown+=50
			AO.time=20
			AO << "[SRED]<B><I>You get more time for killing a Student.</I></B>[_S]"

	if(ticker && ticker.mode && ticker.mode.name == "Delirium")
		for(var/mob/noise/N in world)
			var/X = ""
			var/Q
			if(N && N.mind && (src in N.targets) )
				var/area/A = get_area(src)
				var/B = N.targets.Find(src)
				switch(N.mind.assigned_role)
					if("Kuromaru")
						if(A && B == N.area_targets.Find(A.name) )
							X = "<B><I>[SRED][chaticon(src)][_S] was properly removed from the Theory.</I></B>"
							Q = 1
						else
							X = "[SRED]<B><I>[chaticon(src)] was inaccurately removed from the Theory.</I></B>[_S]"
							N.targets.Remove(src)
							N.new_target(1, B)
							Q = -1
					if("Narrator")
						if( N.active_target == src )
							X = "<B><I>[SRED][chaticon(src)][_S] was correctly removed from the Theory.</I></B>"
							N.active_target = (B < N.targets.len) ? N.targets[B+1] : null
							Q = 1
						else
							X = "[SRED]<B><I>[chaticon(src)] was wrongly removed from the Theory.</I></B>[_S]"
							N.targets.Remove(src)
							N.new_target(1, B)
							Q = -1
					if("Fanatic")
						X = "<B><I>[SRED][chaticon(src)][_S] has died in [SRED][A.name][_S]. A note must be left beside the corpse.</I></B>"
					if("Waifu")
						X = "<B><I>[SRED][chaticon(src)][_S] has died in [SRED][A.name][_S]. The corpse must be marked.</I></B>"
						Q = 1
			else if(N && N.mind && !(src in N.targets) )
				if (ishuman(src.lastattacker))
					var/mob/living/carbon/human/H = src.lastattacker
					if(H.mind && H.mind.special_role == "Sleeper" && H.G == N && N.influence < N.max_influence)
						X = "[SRED]<B><I>[chaticon(src)]'s unscripted murder weakens [SGRE][chaticon(N)][_S]'s influence.</I></B>[_S]"
						Q = -1
			if(X)			for(var/mob/M in list(N,N.H))	M << X
			if(isnum(Q))	N.influence(Q)

	if(ticker && ticker.mode && ticker.mode.name == "Distrust")
		var/mob/living/carbon/human/KILLER = src.lastattacker

		if(src.loc.loc && istype(src.loc.loc,/area/school/freezer))
			for(var/obj/machinery/door/unpowered/freezer/F in world)
				if(F.last_locker && ishuman(F.last_locker))
					KILLER = F.last_locker
					break

		for(var/obj/item/weapon/grab/G in src.grabbed_by)
			if(G.killing && G.assailant && ishuman(G.assailant))
				KILLER = G.assailant
				break

		if(ishuman(KILLER) && istype(KILLER.neck,/obj/item/clothing/neck/collar))
			var/obj/item/clothing/neck/collar/C = KILLER.neck
			C.counter++

			if(C.counter == 1 && clock)	clock.distrust_targets |= KILLER

			if(C.counter > 1 && clock && clock.hours != 5 && clock.hours != 6 && KILLER.mind && KILLER.mind.special_role != "Mastermind")
				KILLER.collar_beep()

			if(KILLER.flash)	flick("deny",KILLER.flash)
			KILLER << "[SRED]<B><I>You have claimed the life of <FONT COLOR=WHITE>[src.real_name]</FONT>.</I></B>[_S]"
			KILLER << sound('sound/jbsounds/kumakuro_killsound.ogg',volume=80)

	if(istype(src.neck,/obj/item/clothing/neck/ctrl_collar))
		var/obj/item/clothing/neck/ctrl_collar/C = src.neck
		if(C.deadman)	C.detonate()

	if(mind && clock)
		var/secs = num2text(clock.seconds)
		if(clock.seconds < 10)	secs = "0[secs]"
		mind.store_memory("Time of death: [clock.hours]:[clock.minutes ? (clock.minutes+1)*10 : "00"]:[secs]", 0)

	if (ticker.mode.name == "Slaughter High" && src.mind && src.mind.special_role == "traitor")
		message_admins("[SRED]Traitor [key_name_admin(src)] has died.[_S]")

	var/cancel
	for (var/mob/M in world)
		if (M.client && !M.stat)
			cancel = 1
			break

	if (!cancel && !abandon_allowed)
		spawn (50)
			cancel = 0
			for (var/mob/M in world)
				if (M.client && !M.stat)
					cancel = 1
					break

			if (!cancel && !abandon_allowed)
				world << "<B>Everyone is dead! Resetting in 30 seconds!</B>"

				spawn (300)
					log_game("Rebooting because of no live players")
					world.Reboot()

	return ..(gibbed)

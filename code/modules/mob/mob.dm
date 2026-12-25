/mob/living/var/now_pushing = null

/proc/ishuman(A)
	if(A && istype(A, /mob/living/carbon/human))
		return 1
	return 0

/proc/isnoise(A)
	if(A && istype(A, /mob/noise))
		return 1
	return 0

/proc/iscarbon(A)
	if(A && istype(A, /mob/living/carbon))
		return 1
	return 0

/proc/isghost(A)
	if(A && istype(A, /mob/dead))
		return 1
	return 0

/proc/isgrab(A)
	if(A && istype(A, /obj/item/weapon/grab))
		return 1
	return 0

/proc/ran_zone(zone, probability)

	if (zone == "mouth" || zone == "eyes")	zone = "head"
	if (probability == null)	probability = 90
	if (probability == 100)		return zone

	switch(zone)
		if("chest")
			if (prob(probability))	return "chest"
			else
				var/t = rand(1, 15)
				if (t < 3)			return "head"
				else if (t < 6)		return "l_arm"
				else if (t < 9)		return "r_arm"
				else if (t < 13)	return "groin"
				else if (t < 14)	return "l_hand"
				else if (t < 15)	return "r_hand"
				else				return "chest"

		if("groin")
			if (prob(probability * 0.9))
				return "groin"
			else
				var/t = rand(1, 8)
				if (t < 4)		return "chest"
				else if (t < 5)	return "r_leg"
				else if (t < 6)	return "l_leg"
				else if (t < 7)	return "l_hand"
				else if (t < 8)	return "r_hand"
				else			return "groin"
		if("head")
			if (prob(probability * 0.75))	return "head"
			else
				if (prob(60))				return "chest"
				else						return "head"
		if("l_arm")
			if (prob(probability * 0.75))	return "l_arm"
			else
				if (prob(60))				return "chest"
				else						return "l_arm"
		if("r_arm")
			if (prob(probability * 0.75))
				return "r_arm"
			else
				if (prob(60))
					return "chest"
				else
					return "r_arm"
		if("r_leg")
			if (prob(probability * 0.75))
				return "r_leg"
			else
				if (prob(60))
					return "groin"
				else
					return "r_leg"
		if("l_leg")
			if (prob(probability * 0.75))
				return "l_leg"
			else
				if (prob(60))
					return "groin"
				else
					return "l_leg"
		if("l_hand")
			if (prob(probability * 0.5))
				return "l_hand"
			else
				var/t = rand(1, 8)
				if (t < 2)
					return "l_arm"
				else if (t < 3)
					return "chest"
				else if (t < 4)
					return "groin"
				else if (t < 6)
					return "l_leg"
				else
					return "l_hand"

		if("r_hand")
			if (prob(probability * 0.5))
				return "r_hand"
			else
				var/t = rand(1, 8)
				if (t < 2)
					return "r_arm"
				else if (t < 3)
					return "chest"
				else if (t < 4)
					return "groin"
				else if (t < 6)
					return "r_leg"
				else
					return "r_hand"

		if("l_foot")
			if (prob(probability * 0.25))
				return "l_foot"
			else
				var/t = rand(1, 5)
				if (t < 2)
					return "l_leg"
				else
					if (t < 3)
						return "r_foot"
					else
						return "l_foot"
		if("r_foot")
			if (prob(probability * 0.25))
				return "r_foot"
			else
				var/t = rand(1, 5)
				if (t < 2)
					return "r_leg"
				else
					if (t < 3)
						return "l_foot"
					else
						return "r_foot"
		else
	return

/proc/stars(n, pr)

	if (pr == null)
		pr = 25
	if (pr <= 0)
		return null
	else
		if (pr >= 100)
			return n
	var/te = n
	var/t = ""
	n = length(n)
	var/p = null
	p = 1
	while(p <= n)
		if ( (text2ascii(copytext(te, p, p + 1)) in list(32,33,42,44,45,46,59,63,126)) || prob(pr) )
			t = "[t][copytext(te, p, p + 1)]"
		else
			t = "[t]_"
		p++
	return t

/proc/stutter(n)
	var/te = html_decode(n)
	var/t = ""
	n = length(n)
	var/p = null
	p = 1
	while(p <= n)
		var/n_letter = copytext(te, p, p + 1)
		if (prob(80))
			if (prob(10))
				n_letter = "[n_letter][n_letter][n_letter][n_letter]"
			else
				if (prob(20))
					n_letter = "[n_letter][n_letter][n_letter]"
				else
					if (prob(5))
						n_letter = null
					else
						n_letter = "[n_letter][n_letter]"
		t = "[t][n_letter]"
		p++
	return copytext(sanitize(t),1,MAX_MESSAGE_LEN)

/proc/findname(msg)
	for(var/mob/M in world)	if (M.real_name == msg)	return M
	return 0

/atom/proc/relaymove()
	return

/obj/item/weapon/grab/proc/attempt_face_slam()
	if(!assailant || !affecting)	return 0
	if(!ishuman(assailant) || !ishuman(affecting))	return 0
	if(!affecting.organs["head"])	return
	return (assailant.zone_sel && (assailant.zone_sel.selecting in list("head","mouth","eyes")) && \
			istype(affecting.organs["head"], /datum/organ/external))

/obj/item/weapon/grab/proc/throw1()
	if(src.state < 2)
		del(src)
		return
	if(src.affecting)
		var/grabee = src.affecting
		spawn(0)
			del(src)
		return grabee
	return null

/obj/item/weapon/grab/proc/synch()
	if (src.assailant.r_hand == src)
		src.hud1.screen_loc = ui_rhand
	else
		src.hud1.screen_loc = ui_lhand
	return

/obj/item/weapon/grab/process()
	if(!src.assailant || !src.affecting)
		del(src)
		return
	if ((!( isturf(assailant.loc) ) || (!( isturf(affecting.loc) ) || (assailant.loc != affecting.loc && get_dist(assailant, affecting) > 1))))
		del(src)
		return
	if (src.assailant.client)
		src.assailant.client.screen -= src.hud1
		src.assailant.client.screen += src.hud1
	if (src.assailant.pulling == src.affecting)
		src.assailant.pulling = null
	if (src.state <= 2)
		src.allow_upgrade = 1
		if ((src.assailant.l_hand && src.assailant.l_hand != src && isgrab(src.assailant.l_hand)))
			var/obj/item/weapon/grab/G = src.assailant.l_hand
			if (G.affecting != src.affecting)
				src.allow_upgrade = 0
		if ((src.assailant.r_hand && src.assailant.r_hand != src && isgrab(src.assailant.r_hand)))
			var/obj/item/weapon/grab/G = src.assailant.r_hand
			if (G.affecting != src.affecting)
				src.allow_upgrade = 0
		if (src.state == 2)
			var/h = src.affecting.hand
			src.affecting.hand = 0
			src.affecting.drop_item()
			src.affecting.hand = 1
			src.affecting.drop_item()
			src.affecting.hand = h
			for(var/obj/item/weapon/grab/G in src.affecting.grabbed_by)	if (G.state == 2)	src.allow_upgrade = 0
		if (src.allow_upgrade)
			src.hud1.icon_state = "reinforce"
		else
			src.hud1.icon_state = "!reinforce"
	else
		if (!( src.affecting.buckled ))
			src.affecting.loc = src.assailant.loc
	if (src.killing && src.state == 3)
		var/energy_drain = 5
		if(ishuman(src.assailant))
			var/mob/living/carbon/human/H = src.assailant
			energy_drain = rand(5,H.get_stat("POW"))
		if(ishuman(src.affecting))
			var/mob/living/carbon/human/C = src.affecting
			C.energy = max(0, C.energy-energy_drain)
			if (C.energy < 10)
				C.paralysis = max(5, C.paralysis)
				C.oxyloss += max(0,rand(0,12) - rand(0,C.get_stat("STA")))
		else
			src.affecting.stunned = max(5, src.affecting.stunned)
			src.affecting.paralysis = max(5, src.affecting.paralysis)
	return

/obj/item/weapon/grab/proc/s_click(obj/screen/S as obj)
	if (src.assailant.next_move > world.time)
		return
	if ((!( src.assailant.canmove ) || src.assailant.lying))
		del(src)
		return
	switch(S.id)
		if(1.0)
			if (src.state >= 3)
				if (!src.killing)
					assailant.visible_message("[SRED][chaticon(assailant)] has temporarily tightened [his(assailant)] grip on [chaticon(affecting)]![_S]")
					src.affecting.weakened = max(5, src.affecting.weakened)
					src.last_suffocate = world.time
					flick("disarm/killf", S)
		else
	return

/obj/item/weapon/grab/proc/s_dbclick(obj/screen/S as obj)
	if ((src.assailant.next_move > world.time && !( src.last_suffocate < world.time + 2 )))	return
	if ((!( src.assailant.canmove ) || src.assailant.lying))
		del(src)
		return
	switch(S.id)
		if(1.0)
			if (src.state < 2)
				if (!src.allow_upgrade)	return
				src.assailant.approach_animation(src.affecting)
				if(assailant.client)	assailant.client.approach(affecting.x < assailant.x, affecting.y > assailant.y)
				src.assailant.visible_message("[SRED][chaticon(assailant)] has grabbed [chaticon(affecting)] aggressively![_S]")
				playsound(assailant.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
				src.state = 2
				src.icon_state = "grabbed1"
				src.assailant.next_move = world.time + GRAB_DELAY
			else if (src.state < 3)
				src.assailant.approach_animation(src.affecting)
				if(assailant.client)	assailant.client.approach(affecting.x < assailant.x, affecting.y > assailant.y)
				assailant.visible_message("[SRED][chaticon(assailant)] puts [chaticon(affecting)] in a headlock![_S]")
				playsound(assailant.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
				assailant.next_move = world.time + GRAB_DELAY
				src.state = 3
				src.icon_state = "grabbed+1"
				if (!affecting.buckled)	src.affecting.loc = src.assailant.loc
				src.hud1.icon_state = "disarm/kill"
				src.hud1.name = "disarm/kill"
			else if (src.state >= 3)
				src.killing = !src.killing
				assailant.next_move = world.time + GRAB_DELAY
				if (src.killing)
					src.hud1.icon_state = "disarm/kill1"
					assailant.visible_message("[SRED][chaticon(assailant)] has tightened [his(assailant)] grip on [chaticon(affecting)]'s neck![_S]")
					playsound(assailant.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
				else
					src.hud1.icon_state = "disarm/kill"
					assailant.visible_message("[SRED][chaticon(assailant)] has loosened the grip on[chaticon(affecting)]'s neck![_S]")
	return

/obj/item/weapon/grab/New()
	..()
	src.hud1 = new /obj/screen/grab( src )
	src.hud1.icon_state = "reinforce"
	src.hud1.name = "Reinforce Grab"
	src.hud1.id = 1
	src.hud1.master = src
	return

/obj/item/weapon/grab/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (M == src.affecting)
		if (src.state < 3)	s_dbclick(src.hud1)
		else				s_click(src.hud1)
		return

/obj/item/weapon/grab/dropped()
	del(src)
	return

/obj/item/weapon/grab/Del()
	del(src.hud1)
	..()
	return

/obj/screen/zone_sel
	name = "Target Zone"
	icon = 'icons/mob/screen1zonesel.dmi'
	icon_state = "blank"
	screen_loc = "EAST+1,NORTH-1"
	var/selecting = "chest"

/obj/screen/zone_sel/MouseDown(location, control,params)
	if (usr != src.master)	return
	var/list/PL = params2list(params)
	var/icon_x = text2num(PL["icon-x"])
	var/icon_y = text2num(PL["icon-y"])
	if (icon_state == "F" && icon_y >= 28)	icon_y += 2
	switch(icon_state)
		if("M","F")
			switch(icon_y)
				if (6 to 9)
					if		(icon_x >= 9  && icon_x <= 15)	selecting = "r_foot"
					else if (icon_x >= 17 && icon_x <= 23)	selecting = "l_foot"
				if (10 to 21)
					if		(icon_x >= 10 && icon_x <= 15)	selecting = "r_leg"
					else if (icon_x >= 17 && icon_x <= 22)	selecting = "l_leg"
				if (22 to 29)
					if		(icon_x < 10)	selecting = "r_hand"
					else if (icon_x > 22)	selecting = "l_hand"
					else	selecting = "groin"
				if (30 to 42)
					if		(icon_x < 10)	selecting = "r_arm"
					else if (icon_x > 22)	selecting = "l_arm"
					else	selecting = "chest"
				if (43 to 45)
					if		(icon_x >= 14 && icon_x <= 18)	selecting = "mouth"
					else if (icon_x >= 8  && icon_x <= 24)	selecting = "head"
				if (46 to 49)
					if		((icon_x >= 12 && icon_x <= 14) || (icon_x >= 18 && icon_x <= 20))	selecting = "eyes"
					else if (icon_x >=   8 && icon_x <= 24)	selecting = "head"
				if (50 to 59)
					if		(icon_x >=  9 && icon_x <= 23)	selecting = "head"

	overlays = null
	overlays += image("icon" = 'icons/mob/screen1zonesel.dmi', "icon_state" = "[selecting][icon_state]")
	return

/obj/screen/grab/Click()
	src.master:s_click(src)
	return

/obj/screen/grab/DblClick()
	if (src.master:assailant.next_move > world.time)	return
	src.master:s_dbclick(src)
	return

/obj/screen/grab/attack_hand()
	return

/obj/screen/grab/attackby()
	return

/obj/screen/Click(location, control, params)
	var/list/pa = params2list(params)
	var/flicker_effect = null

	if (usr != src.master)	return

	switch(src.name)
		if("map")
			var/obj/cctv/C = null
			for(var/obj/cctv/Cc in range(usr,1))	C = Cc
			if(C)	C.attack_hand(usr)

		if("maprefresh")
			var/obj/cctv/seccomp = usr.machine

			if(usr.client && usr.client.eye != usr)	return

			if(seccomp!=null)	seccomp.drawmap(usr)
			else				usr.clearmap()

		if("Action Intent")
			flicker_effect = 1

			if(ismob(usr))
				var/mob/M = usr
				if(M.mind && M.mind.special_role == "Ghoul")	return

			if(pa.Find("left"))
				switch(usr.a_intent)
					if("help")
						usr.a_intent = "disarm"
						usr.hud_used.action_intent.icon_state = "disarm"
					if("disarm")
						usr.a_intent = "grab"
						usr.hud_used.action_intent.icon_state = "grab"
					if("grab")
						usr.a_intent = "hurt"
						usr.hud_used.action_intent.icon_state = "harm"
					if("hurt")
						usr.a_intent = "help"
						usr.hud_used.action_intent.icon_state = "help"
			else
				switch(usr.a_intent)
					if("help")
						usr.a_intent = "hurt"
						usr.hud_used.action_intent.icon_state = "harm"
					if("disarm")
						usr.a_intent = "help"
						usr.hud_used.action_intent.icon_state = "help"
					if("grab")
						usr.a_intent = "disarm"
						usr.hud_used.action_intent.icon_state = "disarm"
					if("hurt")
						usr.a_intent = "grab"
						usr.hud_used.action_intent.icon_state = "grab"

		if("arrowleft")
			if (usr.mind && usr.mind.special_role == "Ghoul")	return
			switch(usr.a_intent)
				if("help")
					usr.a_intent = "hurt"
					usr.hud_used.action_intent.icon_state = "harm"
				if("disarm")
					usr.a_intent = "help"
					usr.hud_used.action_intent.icon_state = "help"
				if("grab")
					usr.a_intent = "disarm"
					usr.hud_used.action_intent.icon_state = "disarm"
				if("hurt")
					usr.a_intent = "grab"
					usr.hud_used.action_intent.icon_state = "grab"

		if("arrowright")
			if (usr.mind && usr.mind.special_role == "Ghoul")	return
			switch(usr.a_intent)
				if("help")
					usr.a_intent = "disarm"
					usr.hud_used.action_intent.icon_state = "disarm"
				if("disarm")
					usr.a_intent = "grab"
					usr.hud_used.action_intent.icon_state = "grab"
				if("grab")
					usr.a_intent = "hurt"
					usr.hud_used.action_intent.icon_state = "harm"
				if("hurt")
					usr.a_intent = "help"
					usr.hud_used.action_intent.icon_state = "help"

		if("Movement Speed")
			flicker_effect = 1
			switch(usr.m_intent)
				if("run")
					usr.m_intent = "walk"
					usr.hud_used.move_intent.icon_state = "walking"
				if("walk")
					if(ishuman(usr))
						var/mob/living/carbon/human/H = usr
						if(energy_percentage(H) <= 5)
							H << "[SMAG]I'm too tired...[_S]"
							return
					usr.m_intent = "run"
					usr.hud_used.move_intent.icon_state = "running"

		if("walk")
			usr.m_intent = "walk"
		if("run")
			usr.m_intent = "run"
		if("hurt")
			usr.a_intent = "hurt"
		if("grab")
			usr.a_intent = "grab"
		if("disarm")
			usr.a_intent = "disarm"
		if("help")
			usr.a_intent = "help"
		if("Reset Machine")
			usr.machine = null
		if("Pulling")
			if(usr.pulling)	flicker_effect = 1
			usr.pulling = null
			if(usr.pullin)	usr.pullin.icon_state = "pull[usr.pulling ? 1 : 0]"
		if("Beauty Sleep")
			if(!ishuman(usr))	return
			flicker_effect = 1
			var/mob/living/carbon/human/H = usr

			if(H.sleepInt)	//sleeping was activated
				if(H.sleeping)	H << "[SGRN]You start regaining your senses.[_S]"
				H.sleepInt = 0
			else			//sleeping not activated
				if(H.sleeping)	H << "[SRED]You can't seem to wake up...[_S]"
				else
					if(H.reagents.has_reagent("stoxin") || H.special == "NARCOLEPSY" || (clock.hours in list(4,5,6)))
						H.sleeping += 5
						H.sleepInt = 1
					else	H << "[SMAG]Who could sleep at a time like this?![_S]"
		if("Rest")
			if(usr.stat || usr.paralysis || usr.stunned)	return
			if(!usr.resting)
				if(usr.weakened)
					if(usr.last_special <= world.time)
						var/STA_bonus = 0.0
						if(ishuman(usr))
							var/mob/living/carbon/human/H = usr
							STA_bonus = rand(1,H.get_stat("STA"))

						usr << "[SGRN]You try getting up...[_S]"
						usr.weakened = max(0,usr.weakened-2)
						flicker_effect = 1
						usr.last_special = world.time + (usr.weakened > 0 ? 20-STA_bonus : 60)
				else
					usr.resting = 1
					flicker_effect = 1
			else
				usr.resting = 0
				flicker_effect = 1
		if("Throw Held Item")
			if (!usr.stat && isturf(usr.loc) && !usr.restrained())
				flicker_effect = 1
				usr:toggle_throw_mode()
		if("Drop Held Item")
			if(usr.equipped() && !usr.stat)	flicker_effect = 1
			usr.drop_item_v()
		if("swap")
			usr:swap_hand()
		if("Swap Hands")
			flicker_effect = 1
			usr:swap_hand()
		if("Nurse-Chan's Check-up")
			if (ishuman(usr))
				var/mob/living/carbon/human/H = usr
				H << "[SMAG]<B>==================</B>[_S]<BR>[SBLU]Nurse-Chan's Check-up:[_S]"
				for(var/A in H.organs)
					if(istype(H.organs[A],/datum/organ/external))
						var/datum/organ/external/ORG = H.organs[A]
						var/hurt_txt = "#00FF00>Ok!"
						var/dmg_type = "brute"
						var/B = (ORG.bleeding)	? " <FONT COLOR=RED>(BLEEDING)</FONT>" : null
						var/B2 = (ORG.bandages)	? " <FONT COLOR=BLUE>(BANDAGED)</FONT>" : null
						if (ORG.brute_dam < ORG.burn_dam)	dmg_type = "burn"

						switch(dmg_type)
							if("brute")
								switch(ORG.brute_dam)
									if(1  to 15)	hurt_txt = "#20DF00>Superficial Cuts"
									if(16 to 30)	hurt_txt = "#609F00>Moderate"
									if(31 to 50)	hurt_txt = "#A06000>Badly Hurt"
									if(51 to 70)	hurt_txt = "#C04000>Deep Lacerations"
									if(71 to 90)	hurt_txt = "#DF2000>Severe Trauma"
									if(91 to INFINITY)	hurt_txt = "#FF0000>SITUATION CRITICAL"
							if("burn")
								switch(ORG.burn_dam)
									if(1  to 15)	hurt_txt = "#20DF00>Small Blisters"
									if(16 to 30)	hurt_txt = "#609F00>1st Degree"
									if(31 to 50)	hurt_txt = "#A06000>2nd Degree"
									if(51 to 70)	hurt_txt = "#C04000>3rd Degree"
									if(71 to 90)	hurt_txt = "#DF2000>4th Degree"
									if(91 to INFINITY)	hurt_txt = "#FF0000>SITUATION CRITICAL"

						H << "<B>[capitalize(parse_zone(ORG.name))]: <FONT COLOR=[hurt_txt]</FONT>[B][B2]</B>"
				H << "[SMAG]<B>==================</B>[_S]"
				H << sound('sound/jbsounds/buttonnurse.ogg')
				src.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
				if(src.color)	animate(src, transform = null, color=null, time = 3, easing = SINE_EASING)
		if("Memories")
			if (!usr.stat && !usr.sleeping)
				flicker_effect = 1
				usr.memory()
		if("Fight")
			if (!usr.stat && !usr.sleeping && ishuman(usr))
				flicker_effect = 1
				var/mob/living/carbon/human/H = usr
				H.fight_mode()
		if("Close Eyes")
			if (!usr.stat && isturf(usr.loc) && ishuman(usr))
				var/mob/living/carbon/human/H = usr

				flicker_effect = 1
				H.closeEye = !H.closeEye
				var/word = "close"
				if(!H.closeEye)
					word = "open"
					H << "[SBLU]You [word] your eyes.[_S]"
				if(H.eye_icon)	H.eye_icon.icon_state = "eye_[word]"
				H.visible_message("[chaticon(H)] [word]s [his(H)] eyes.")
		if("My Mood")
			if (!usr.stat && usr.mood_icon)
				usr << sound('sound/jbsounds/buttonclick.ogg',volume=80)
				src.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
				if(src.color)	animate(src, transform = null, color=null, time = 3, easing = SINE_EASING)

				var/mood = input(usr,"How do I feel right now?","Mood","Neutral") as null|anything in \
				list("Neutral","Happy","Sad","Mad","Shy","Shocked","Sweating","Confused","Evil","Sleepy","Excited","In Love","Disbelief")

				if(!mood || !usr.mood_icon)	return
				usr.mood_icon.icon_state = "mood_[mood]"
				usr.say("*[mood]")
		if("Resist")
			if (usr.next_move > world.time)	return
			flicker_effect = 1
			usr.next_move = world.time + 10
			if (!usr.stat && usr.health > 0 && !usr.paralysis || !usr.restrained() )
				for(var/obj/item/weapon/grab/G in usr.grabbed_by)
					if(!ishuman(usr) || !ishuman(G.assailant))	return
					var/mob/living/carbon/human/V = usr
					var/mob/living/carbon/human/A = G.assailant
					if (G.state == 1)
						if (rand(1,V.get_stat("POW")**1.75) > rand(1,A.get_stat("POW")*2))
							usr.visible_message("[SRED][chaticon(V)] has broken free of [chaticon(A)]'s hold![_S]")
							usr.next_move = world.time
							if(V.weakened)	V.weakened = max(0,V.weakened-2)
							del(G)
							return
					else if (G.state == 2)
						if (rand(1,V.get_stat("POW")*2.25) > rand(1,A.get_stat("POW")*5))
							usr.visible_message("[SRED][chaticon(V)] has broken free of [chaticon(A)]'s grip![_S]")
							usr.next_move = world.time
							if(V.weakened)	V.weakened = max(0,V.weakened-3)
							del(G)
							return
					else if (G.state == 3)
						if (prob(ceil(V.get_stat("POW")/rand(1,3))))
							usr.visible_message("[SRED][chaticon(V)] has broken free of [chaticon(A)]'s headlock![_S]")
							usr.next_move = world.time
							if(V.weakened)	V.weakened = max(0,V.weakened-5)
							del(G)
							return
					usr.visible_message("[SRED][chaticon(V)] struggles, to no avail![_S]")

			if(usr.handcuffed && usr.canmove && (usr.last_special <= world.time))
				usr.visible_message("[SRED]<B>[chaticon(usr)] attempts to remove [usr.handcuffed]!</B>[_S]")
				if(iscarbon(usr))
					var/mob/living/carbon/C = usr
					usr.last_special = world.time + (60 / (C.get_stat("HEC") / 10))
					var/INT_roll = floor(C.get_stat("INT")**(rand(10,17)/10)) + (C.get_stat("INT")/rand(3,6))
					var/difficulty = C.handcuffed.difficulty  + rand(0,20)
					if(!do_after(C, 60))	return
					if(!C.handcuffed) return
					if(INT_roll > difficulty)
						C.visible_message("[SRED]<B>[chaticon(C)]  manages to remove [usr.handcuffed]!</B>[_S]",\
						"[SBLU]You successfully remove [C.handcuffed].[_S]")
						C.handcuffed.loc = C.loc
						C.handcuffed = null
					else	C.visible_message("[SRED][chaticon(C)] can't figure out how to break out of [C.handcuffed].[_S]")
					return

			if (usr.buckled && !usr.stat && (usr.last_special <= world.time))
				if(ishuman(usr))
					var/mob/living/carbon/human/H = usr
					if(istype(usr.buckled,/obj/stool/kitchenspike))
						if(!H.buckled) return
						H.last_special = world.time + (60 / (H.get_stat("HEC") / 10))
						H.visible_message("[SRED]<B>[chaticon(usr)] attempts to remove [himself(usr)] from [H.buckled]!</B>[_S]")
						var/POW_roll = floor(H.get_stat("POW")**(rand(10,16)/10)) + (H.get_stat("POW")/rand(3,6))
						if(!do_after(H, 100))	return
						if(POW_roll >= 55)
							H.visible_message("[SRED]<B>[chaticon(H)] manages to remove [himself(H)] from [H.buckled]!</B>[_S]",\
							"[SBLU]You get out of [H.buckled].[_S]")
							H.anchored = 0
							H.buckled.buckled = null
							H.buckled = null
							H.Weaken(5)
							playsound(H.loc, 'sound/jbsounds/meathook_remove.ogg', 80)
						else
							playsound(H.loc, 'sound/jbsounds/meathook_puton.ogg', 80)
							H.visible_message("[SRED]<I>[chaticon(H)] impales [himself(H)] further into [H.buckled]!</I>[_S]")
							if(H.organs["chest"])
								var/datum/organ/external/C = H.organs["chest"]
								C.take_damage(rand(6,12), 0)
								C.bleed(5)
								H.UpdateDamageIcon()
								H.updatehealth()
					else
						H.buckled.attack_hand(H)
		else
			src.DblClick()

	if(flicker_effect && !src.overlays.len)
		usr << sound('sound/jbsounds/buttonclick.ogg',volume=80)
		src.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
		if(src.color)	animate(src, transform = null, color=null, time = 3, easing = SINE_EASING)

	return

/obj/screen/attack_hand(mob/user as mob, using)
	user.db_click(src.name, src)
	return

/obj/screen/proc/error(var/atom/A)
	src.color = "#FF0000"
	spawn(1)	animate(src, color=null, time=2, easing=SINE_EASING)
	if(ismob(A))
		var/mob/M = A
		M << sound('sound/jbsounds/progbar_x.ogg',volume=20)
		if(M.client)
			var/image/IMG = image('icons/effects/JB_progress_bar.dmi', M, "X", 10)
			IMG.pixel_y = 24
			M.client.images |= IMG
			spawn(3)
				if(M && M.client)	M.client.images -= IMG
				del(IMG)

/obj/equip_e/proc/process()
	return

/obj/equip_e/proc/done()
	return

/obj/equip_e/New()
	if (!ticker)
		del(src)
		return
	spawn(100)
		del(src)
		return
	..()
	return

/proc/has_appendage(mob/M)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		return (H.d_size)
	return (M.gender == MALE)

/mob/living/carbon/human/Topic(href, href_list)
	if (href_list["h"] && usr.zone_sel && !usr.stat && in_range(src, usr) && ticker && usr.last_special <= world.time)
		var/body_part = usr.zone_sel.selecting
		var/obj/item/fitm = null
		if(body_part == "r_hand" || body_part == "l_hand")
			body_part = "hands"
			if(usr.restrained())
				usr << "[SRED]Your hands are tied![_S]"
				return
			fitm = usr.equipped()

		var/msg = ""
		var/sound = null
		var/impotent = (usr.gender == MALE && usr.h_scene_meter <= -10)

		if(body_part == "cock" && src.gender == MALE && usr.h_scene_meter <= -10)
			usr << "[SMAG]It's too soft for use![_S]"
			return

		switch(href_list["h"])
			if("mouth")
				switch(body_part)
					if("mouth")
						if(usr.is_covered("mouth"))
							usr << "[SRED]Your mouth is covered![_S]"
							return
						sound = "kiss"
						if(usr.a_intent == "help")	msg = "[chaticon(usr)] kisses [chaticon(src)] on the lips!"
						else	msg = "[chaticon(usr)] forces [his(usr)] tongue into [chaticon(src)]'s mouth!"

						if(istype(usr.wear_mask,/obj/item/clothing/mask/blood) && !src.wear_mask)
							src.equip_if_possible(new /obj/item/clothing/mask/blood(src), slot_wear_mask)
						else if(istype(src.wear_mask,/obj/item/clothing/mask/blood) && !usr.wear_mask && ishuman(usr))
							var/mob/living/carbon/human/H = usr
							H.equip_if_possible(new /obj/item/clothing/mask/blood(H), slot_wear_mask)

					if("chest")
						if(usr.gender == FEMALE)
							if(usr.is_covered("chest"))
								usr << "[SRED]Your chest is covered![_S]"
								return
							sound = "kiss"
							msg = "[chaticon(usr)] makes [chaticon(src)] [pick("suck on","lick","kiss")] her breasts!"
						else usr << "[SMAG]I don't know how to do that![_S]"
					if("groin")
						if(usr.is_covered("groin"))
							usr << "[SRED]Your parts are covered![_S]"
							return
						if(impotent)
							usr << "[SMAG]I can't get it up yet![_S]"
							return
						if(has_appendage(usr))	msg = "[chaticon(usr)] forces [his(usr)] cock into [chaticon(src)]'s mouth!"
						else	msg = "[chaticon(usr)] forces [chaticon(src)] to lick [his(usr)] pussy!"
						sound = "suck"
					if("hands")
						if(usr.a_intent == "hurt")	msg = "[chaticon(usr)] puts [his(usr)] hand over [chaticon(src)]'s mouth!"
						else	msg = "[chaticon(usr)] pushes [fitm ? chaticon(fitm) : "a finger"] into [chaticon(src)]'s mouth!"
					else	usr << "[SMAG]I don't know how to do that![_S]"
			if("oppai")
				switch(body_part)
					if("mouth")
						if(src.wear_suit || src.w_uniform)
							usr << "[SRED]Her chest is covered![_S]"
							return
						if(usr.is_covered("mouth"))
							usr << "[SRED]Your mouth is covered![_S]"
							return
						msg = "[chaticon(usr)] [pick("kisses","licks","sucks on")] [chaticon(src)]'s breasts!"
						sound = "suck"
					if("hands")
						msg = "[chaticon(usr)] [pick("fondles","gropes","massages","touches")] [chaticon(src)]'s breasts!"
					if("chest")
						if(usr.gender == FEMALE)
							msg = "[chaticon(usr)] rubs her breasts against [chaticon(src)]'s chest!"
						else usr << "[SMAG]I don't know how to do that![_S]"
					if("groin")
						if(src.wear_suit || src.w_uniform)
							usr << "[SRED]Her chest is covered![_S]"
							return
						if(usr.is_covered("groin"))
							usr << "[SRED]Your parts are covered![_S]"
							return
						if(impotent)
							usr << "[SMAG]I can't get it up yet![_S]"
							return
						if(has_appendage(usr))
							msg = "[chaticon(usr)] fucks [chaticon(src)]'s breasts!"
							sound = "fuck"
						else	msg = "[chaticon(usr)] rubs [his(usr)] pussy on [chaticon(src)]'s breasts!"
					else	usr << "[SMAG]I don't know how to do that![_S]"
			if("ass")
				switch(body_part)
					if("mouth")
						if(src.trousers)
							usr << "[SRED]It's covered![_S]"
							return
						if(usr.is_covered("mouth"))
							usr << "[SRED]Your mouth is covered![_S]"
							return
						msg = "[chaticon(usr)] [pick("kisses","licks","lightly bites")] [chaticon(src)]'s butt!"
						sound = "kiss"
					if("hands")
						if(usr.a_intent == "grab")
							msg = "[chaticon(usr)] [pick("fondles","gropes","massages","touches")] [chaticon(src)]'s butt!"
						else if(usr.a_intent == "disarm")
							msg = "[chaticon(usr)] [pick("slaps","smacks")] [chaticon(src)]'s butt[fitm ? " with [chaticon(fitm)]" : ""]!"
							sound = 'sound/jbsounds/H/spank1.ogg'
						else if(!src.is_covered("groin"))
							msg = "[chaticon(usr)] inserts [fitm ? chaticon(fitm) : "a finger"] into [chaticon(src)]'s ass!"
							sound = "fuck"
						else	usr << "[SMAG]I don't know how to do that![_S]"
					if("groin")
						if(usr.is_covered("groin"))
							usr << "[SRED]Your parts are covered![_S]"
							return
						if(src.is_covered("groin"))
							usr << "[SRED]It's covered![_S]"
							return
						if(impotent)
							usr << "[SMAG]I can't get it up yet![_S]"
							return
						if(has_appendage(usr))
							msg = "[chaticon(usr)] fucks [chaticon(src)]'s ass!"
							sound = "fuck"
							src.weakened = min(src.weakened+2,3)
						else	usr << "[SMAG]I don't know how to do that![_S]"
					else	usr << "[SMAG]I don't know how to do that![_S]"
			if("vagina")
				if(has_appendage(src))
					usr << "[SMAG]I don't know how to do that![_S]"
					return
				if(src.is_covered("groin"))
					usr << "[SRED][capitalize(his(src))] pussy is covered![_S]"
					return
				switch(body_part)
					if("mouth")
						if(usr.is_covered("mouth"))
							usr << "[SRED]Your mouth is covered![_S]"
							return
						msg = "[chaticon(usr)] [pick("tongues around","licks","kisses","sucks on")] [chaticon(src)]'s pussy!"
						sound = "suck"
					if("hands")
						if(usr.a_intent == "help")	msg = "[chaticon(usr)] slowly rubs on [chaticon(src)]'s pussy!"
						else
							msg = "[chaticon(usr)] inserts [fitm ? chaticon(fitm) : "a finger"] into [chaticon(src)]'s pussy!"
							sound = "fuck"
					if("groin")
						if(usr.is_covered("groin"))
							usr << "[SRED]Your parts are covered![_S]"
							return
						if(impotent)
							usr << "[SMAG]I can't get it up yet![_S]"
							return
						if(has_appendage(usr))
							msg = "[chaticon(usr)] [pick("fucks","penetrates","makes sweet love to","shoves [his(usr)] dick into")] \
							[chaticon(src)]!"
							sound = "fuck"
							src.weakened = min(src.weakened+2,3)
						else
							msg = "[chaticon(usr)] and [chaticon(src)] rub their pussies together!"
					else	usr << "[SMAG]I don't know how to do that![_S]"
			if("cock")
				if(!has_appendage(src))
					usr << "[SMAG]I don't know how to do that![_S]"
					return
				if(src.is_covered("groin"))
					usr << "[SRED][capitalize(his(src))] cock is covered![_S]"
					return
				switch(body_part)
					if("mouth")
						if(usr.is_covered("mouth"))
							usr << "[SRED]Your mouth is covered![_S]"
							return
						msg = "[chaticon(usr)] [pick("licks around","licks","kisses","sucks on","swallows")] [chaticon(src)]'s cock!"
						sound = pick("kiss","suck")
					if("chest")
						if(usr.is_covered("chest"))
							usr << "[SRED]Your chest is covered![_S]"
							return
						msg = "[chaticon(usr)] rubs [his(usr)] breasts on [chaticon(src)]'s cock!"
						sound = "fuck"
					if("hands")
						msg = "[chaticon(usr)] strokes [chaticon(src)]'s cock!"
					if("groin")
						if(usr.is_covered("groin"))
							usr << "[SRED]Your parts are covered![_S]"
							return
						if(has_appendage(usr))
							msg = "[chaticon(usr)] and [chaticon(src)]'s katanas clash!"
						else
							msg = "[chaticon(usr)] [pick("rides","bounces on","takes in")] [chaticon(src)]'s cock!"
							sound = "fuck"

					else	usr << "[SMAG]I don't know how to do that![_S]"
			else			usr << "[SMAG]I don't know how to do that![_S]"
		if(msg)
			if(sound)	playsound(usr.loc, sound, 75)
			usr.friendly_approach(src)
			usr.visible_message("[SSEX][msg][_S]")
			usr.last_special = world.time + 6

			usr.h_scene_meter+=(prob(85)?1:0)
			src.h_scene_meter+=(prob(85)?1:0)
			if(usr.h_scene_meter >= 50)	usr.h_scene_finish()
			if(src.h_scene_meter >= 50)	src.h_scene_finish()
			if(usr.pain && prob(h_scene_meter*1.5))	flick("love",usr.pain)
			if(src.pain && prob(h_scene_meter*1.5))	flick("love",src.pain)
			if(iscarbon(usr) && src.stat == 2)
				var/mob/living/carbon/C = usr
				C.denpa_up(0.01,0.3)

			if(src.gender == FEMALE && prob(src.h_scene_meter/rand(2,3)))	src.emote("moan")
			if(usr.gender == FEMALE && prob(usr.h_scene_meter/rand(2,3)))	usr.emote("moan")

			if(ticker && ticker.round_special == "Deflowering" && ticker.RS_mod)
				var/mob/living/carbon/human/H  = null
				var/mob/living/carbon/human/H2 = null

				if(src.real_name == ticker.RS_mod && has_appendage(usr) && href_list["h"] == "vagina" && body_part == "groin")
					H  = usr
					H2 = src
				else if(usr.real_name == ticker.RS_mod && has_appendage(src) && href_list["h"] == "cock" && body_part == "groin")
					H  = src
					H2 = usr

				if(H && H2)
					ticker.RS_mod = null
					if(H2.mind)	H2.mind.assigned_role = "Deflowered"
					if(H.mind)	H.mind.assigned_role  = "Deflowerer"
					H2.denpa_surprise()
					H.denpa_surprise()
					for(var/A in stats)	H.stat_alt(A, rand(4,6))
					H2 << "[SSEX]<BR><B>You have been DEFLOWERED!</B><BR>A horrible mixture of shame and guilt washes over you in the middle of \
the act. You wish you had just stayed home today. The body next to yours barely seems real and its movements seem jarringly mechanical. \
However, there is nothing you can do now.<BR><BR><B><I>You are a new woman.</I></B><BR>[_S]"
					H << "[SSEX]<BR><B><I><U>YOU DEFLOWER [chaticon(H2)]!<BR>YEAH! WAIT UNTIL THE GUYS HEAR ABOUT THIS!</U></I></B><BR>[_S]"

	if (href_list["mach_close"])
		var/t1 = "window=[href_list["mach_close"]]"
		src.machine = null
		src << browse(null, t1)

	if (href_list["bugged"])
		if(ishuman(usr) && src.bugged && usr.canmove && !usr.stat && !usr.restrained() && (src in view(7,usr)))

			if(!in_range(src, usr))
				usr << "[SMAG]I need to get closer to [chaticon(src)].[_S]"
				return

			usr.visible_message("[SBLU][chaticon(usr)] removes [chaticon(src.bugged)] from [chaticon(src)]'s neck.[_S]")
			src.bugged.loc = get_turf(src)
			src.bugged = null

	if ((href_list["item"] && !usr.stat && usr.canmove && !( usr.restrained() ) && in_range(src, usr) && ticker))
		var/obj/equip_e/human/O = new /obj/equip_e/human(  )
		O.source = usr
		O.target = src
		O.item = usr.equipped()
		O.s_loc = usr.loc
		O.t_loc = src.loc
		O.place = href_list["item"]
		spawn( 0 )
			O.process()
			return
	..()
	return

/mob/proc/h_scene_finish()
	if(src.h_scene_meter >= 50)
		src.h_scene_meter -= rand(65,85)
		src.visible_message("[SSEX]<I>[chaticon(src)] climaxes!</I>[_S]")
		if(gender == FEMALE)	playsound(loc, (!istype(src.wear_mask, /obj/item/weapon/handcuffs/tape) ? "moan" : "moangag"), 100)
		if(isturf(src.loc)) new/obj/decal/cleanable/goo(src.loc)

/mob/proc/show_message(msg, type, alt, alt_type)
	if(!src.client)	return
	if (type)
		if ((type & 1 && (src.sdisabilities & 1 || (src.blinded || src.paralysis))))
			if (!( alt ))
				return
			else
				msg = alt
				type = alt_type
		if ((type & 2 && (src.sdisabilities & 4)))
			if (!( alt ))
				return
			else
				msg = alt
				type = alt_type
				if ((type & 1 && src.sdisabilities & 1))
					return
	// Added voice muffling for Issue 41.
	if (src.stat == 1 || src.sleeping > 0)
		if(prob(90))	return
		src << "<I>... You can almost hear someone talking ...</I>"
	else
		src << msg
	return

// Show a message to all mobs in sight of this one
// This would be for visible actions by the src mob
// message is the message output to anyone who can see e.g. "[src] does something!"
// self_message (optional) is what the src mob sees  e.g. "You do something!"
// blind_message (optional) is what blind people will hear e.g. "You hear something!"

/mob/visible_message(var/message, var/self_message, var/blind_message)
	for(var/mob/M in viewers(src))
		var/msg = message
		if(self_message && M==src)	msg = self_message
		M.show_message(msg, 1, blind_message, 2)

// Show a message to all mobs in sight of this atom
// Use for objects performing visible actions
// message is output to anyone who can see, e.g. "The [src] does something!"
// blind_message (optional) is what blind people will hear e.g. "You hear something!"
/atom/proc/visible_message(var/message, var/blind_message)
	for(var/mob/M in viewers(src))	M.show_message( message, 1, blind_message, 2)

/mob/proc/movement_delay()
	return 0

/mob/proc/Life()
	return

/mob/proc/update_clothing()
	return

/mob/proc/death(gibbed)
	src.timeofdeath = world.time
	return

/mob/proc/restrained()
	if (src.handcuffed)
		return 1
	return

/mob/proc/db_click(text, t1)
	var/obj/item/weapon/W = src.equipped()
	switch(text)
		if("mask")
			if (src.wear_mask)
				return
			if (!( istype(W, /obj/item/clothing/mask) ))
				return
			src.u_equip(W)
			src.wear_mask = W
			W.equipped(src, text)
		if("back")
			if ((src.back || !( istype(W, /obj/item/weapon) )))
				return
			if (!( W.flags & 1 ))
				return
			src.u_equip(W)
			src.back = W
			W.equipped(src, text)
		else
	return


/mob/living/carbon/proc/swap_hand()
	src.hand = !src.hand
	if (src.hands)	src.hands.dir = (src.hand) ? SOUTH : NORTH
	if (src.hands_selecting_icon)
		hands_selecting_icon.dir = (!src.hand) ? SOUTH : NORTH
		hands_selecting_icon.screen_loc = (!src.hand) ? ui_rhand : ui_lhand
	return

/mob/proc/drop_item_v()
	if (src.stat == 0)	drop_item()
	return

/mob/proc/drop_from_slot(var/obj/item/item, var/sound=0)
	if(!item)	return
	if(!(item in src.contents))	return
	u_equip(item)
	if (src.client)	src.client.screen -= item
	if (item)
		item.loc = src.loc
		item.dropped(src)
		if (item)	item.layer = initial(item.layer)
	var/turf/T = get_turf(src.loc)
	T.Entered(item)

	if(sound && item && istype(item.loc,/turf))
		if(item.dropsound.len)	playsound(item.loc, pick(item.dropsound), 20)
		weak_shake(item)
	return

/mob/proc/drop_item(var/sound = 1, active=1)
	var/obj/item/W = active ? src.equipped() : src.other_equipped()
	if(istype(W, /obj/item/weapon/twohanded/offhand))
		var/obj/item/weapon/twohanded/offhand/X = W
		W = X.OG

	if (W)
		u_equip(W)
		if (src.client)	src.client.screen -= W
		if (W)
			W.loc = src.loc
			W.dropped(src)
			if (W)	W.layer = initial(W.layer)
			if (istype(W,/obj/item/clothing/mask/cigarette))
				var/obj/item/clothing/mask/cigarette/C = W
				spawn(6)	C.put_out(src)
		var/turf/T = get_turf(src.loc)
		T.Entered(W)
		if(sound && W && istype(W.loc,/turf))
			if(W.dropsound.len)	playsound(W.loc, pick(W.dropsound), 20)
			weak_shake(W)
	return

/mob/proc/reset_view(atom/A)
	if (src.client)
		if (istype(A, /atom/movable))
			src.client.perspective = EYE_PERSPECTIVE
			src.client.eye = A
		else
			if (isturf(src.loc))
				src.client.eye = src.client.mob
				src.client.perspective = MOB_PERSPECTIVE
			else
				src.client.perspective = EYE_PERSPECTIVE
				src.client.eye = src.loc
	return

/mob/proc/equipped()
	if (src.hand)	return src.l_hand
	else			return src.r_hand
	return

/mob/proc/other_equipped()
	if (src.hand)	return src.r_hand
	else			return src.l_hand
	return

/mob/proc/show_inv(mob/user as mob)
	if(isghost(src))	return
	user.machine = src

	var/dat = "<TT>\n<B><FONT size=3>[name]</FONT></B><BR>\
	\n\t<B>Head(Mask):</B> <A href='?src=\ref[src];item=mask'>[wear_mask ? wear_mask.name : "Nothing"]</A><BR>\
	\n\t<B>Left Hand:</B> <A href='?src=\ref[src];item=l_hand'>[l_hand ? l_hand.name : "Nothing"]</A><BR>\
	\n\t<B>Right Hand:</B> <A href='?src=\ref[src];item=r_hand'>[r_hand ? r_hand.name : "Nothing"]</A><BR>\
	\n\t<B>Back:</B> <A href='?src=\ref[src];item=back'>[back ? back.name : "Nothing"]</A><BR>\
	\n\t[src.handcuffed ? "<A href='?src=\ref[src];item=handcuff'>Handcuffed</A>" : "<A href='?src=\ref[src];item=handcuff'>Not Handcuffed</A>"]<BR>\
	\n\t<A href='?src=\ref[src];item=pockets'>Empty Pockets</A><BR>\
	\n<A href='?src=\ref[user];mach_close=mob[src.name]'>Close</A><BR>\
	\n</TT>"

	user << browse(dat, "window=mob[name];size=325x500")
	onclose(user, "mob[name]")
	return

/mob/proc/u_equip(W as obj)
	if (W == src.r_hand)
		src.r_hand = null
	else if (W == src.l_hand)
		src.l_hand = null
	else if (W == src.handcuffed)
		src.handcuffed = null
	else if (W == src.back)
		src.back = null
	else if (W == src.wear_mask)
		src.wear_mask = null

	update_clothing()

/mob/proc/ret_grab(obj/list_container/mobl/L as obj, flag)
	if ((!( isgrab(src.l_hand) ) && !( isgrab(src.r_hand) )))
		if (!( L ))
			return null
		else
			return L.container
	else
		if (!( L ))
			L = new /obj/list_container/mobl( null )
			L.container += src
			L.master = src
		if (isgrab(src.l_hand))
			var/obj/item/weapon/grab/G = src.l_hand
			if (!( L.container.Find(G.affecting) ))
				L.container += G.affecting
				G.affecting.ret_grab(L, 1)
		if (isgrab(src.r_hand))
			var/obj/item/weapon/grab/G = src.r_hand
			if (!( L.container.Find(G.affecting) ))
				L.container += G.affecting
				G.affecting.ret_grab(L, 1)
		if (!( flag ))
			if (L.master == src)
				var/list/temp = list(  )
				temp += L.container
				//L = null
				del(L)
				return temp
			else
				return L.container
	return

/mob/verb/memory()
	set name = "Memories"

	if(absorbed_minds.len && mind)
		var/list/L = absorbed_minds
		L[src.real_name] = src.mind
		var/datum/mind/M = input("Select the target Memory: ", "Target Memory", null) as null|anything in L
		if(M && istype(absorbed_minds[M], /datum/mind))	absorbed_minds[M].show_memory(src)
		return

	if(mind)	mind.show_memory(src)
	else if(isghost(src))
		var/mob/dead/observer/O = src
		if(O.corpse && O.corpse.mind)	O.corpse.mind.show_memory(src)

/mob/verb/add_memory(msg as message)
	set name = "Add Note"

	msg = copytext(msg, 1, MAX_MESSAGE_LEN)
	msg = sanitize(msg)

	mind.store_memory(msg)

/mob/proc/store_memory(msg as message, popup, sane = 1)
	msg = copytext(msg, 1, MAX_MESSAGE_LEN)

	if (sane)
		msg = sanitize(msg)

	if (length(src.memory) == 0)
		src.memory += msg
	else
		src.memory += "<BR>[msg]"

	if (popup)
		src.memory()

/mob/verb/fightmode()
	set hidden = 1

	if(src.fight_icon)	src.fight_icon.Click()

/mob/verb/change_zone_sel(limb as text)
	set hidden = 1
	if(src.zone_sel && istype(src.zone_sel,/obj/screen/zone_sel))
		var/obj/screen/zone_sel/ZS = src.zone_sel
		var/sl_limb = ZS.selecting
		var/parameters

		switch(limb)
			//5
			if("head")
				switch(sl_limb)
					if("head")	parameters = "icon-x=12;icon-y=46;"//target eyes
					if("eyes")	parameters = "icon-x=16;icon-y=43;"	//target mouth
					else		parameters = "icon-x=20;icon-y=50;"	//target head
			//6
			if("chest")
				switch(sl_limb)
					if("chest")	parameters = "icon-x=8;icon-y=30;"	//target r_arm
					if("r_arm")	parameters = "icon-x=24;icon-y=30;"	//target l_arm
					else		parameters = "icon-x=20;icon-y=30;"	//target chest
			//7
			if("groin")
				switch(sl_limb)
					if("groin")	parameters = "icon-x=8;icon-y=22;"	//target r_hand
					if("r_hand")parameters = "icon-x=24;icon-y=22;"	//target l_hand
					else		parameters = "icon-x=20;icon-y=22;"	//target groin
			//8
			if("legs")			parameters = (sl_limb == "l_leg") ? "icon-x=10;icon-y=10;" : "icon-x=20;icon-y=10;"
			//9
			if("feet")			parameters = (sl_limb == "l_foot") ? "icon-x=10;icon-y=6;" : "icon-x=18;icon-y=6;"

		if(parameters)	src.zone_sel.MouseDown(params=parameters)

mob/proc/change_dir(n)
	if(n in alldirs)
		dir = n
		update_vision_cone()

/mob/verb/eastface()
	set hidden = 1
	if(lying || stunned)	return
	client.move_delay += movement_delay()
	change_dir(EAST)
	return 1

/mob/verb/westface()
	set hidden = 1
	if(lying || stunned)	return
	client.move_delay += movement_delay()
	change_dir(WEST)
	return 1

/mob/verb/northface()
	set hidden = 1
	if(lying || stunned)	return
	client.move_delay += movement_delay()
	change_dir(NORTH)
	return 1

/mob/verb/southface()
	set hidden = 1
	if(lying || stunned)	return
	client.move_delay += movement_delay()
	change_dir(SOUTH)
	return 1

/mob/verb/cmd_rules()
	set name = "Rules"
	set hidden = 1
	var/rules = file2text("config/rules.html")

	if (rules && client)
		src << browse_rsc('icons/COOL1.gif', "gif.gif")
		var/dat = "<HTML><HEAD><STYLE>hr{border: 1px dashed silver;}body{font-size:14px;background-color:black;color:silver;\
		font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY>[rules]</BODY></HTML>"
		src << sound('sound/jbsounds/buttonclick.ogg',volume=80)
		src << browse(dat, "window=jbwindow;size=500x500")

/mob/verb/cmd_faq()
	set name = "FAQ"
	set hidden = 1
	var/faq = file2text("config/faq/faq.html")

	if (faq && client)
		for(var/A in list('config/faq/ZONESEL.png','config/faq/INTENT.png','config/faq/PULL.png','config/faq/DROP.png','config/faq/THROW.png',\
		'config/faq/FIGHT.png','config/faq/SLEEP.png','config/faq/REST.png','config/faq/MOOD.png','config/faq/EYE.png','config/faq/NOTES.png',\
		'config/faq/MOV.png','config/faq/RESIST.png','config/faq/NURSE.png') )	src << browse_rsc(A)
		src << browse_rsc('icons/COOL1.gif', "BG.gif")
		var/dat = "<HTML><BODY>[faq]</BODY></HTML>"
		src << sound('sound/jbsounds/buttonclick.ogg',volume=80)
		src << browse(dat, "window=jbwindow;size=500x500")


/mob/verb/cmd_changelog()
	set name = "Changelog"
	set hidden = 1
	var/changelog = file2text("config/changelog.html")

	if (changelog && client)
		src << browse_rsc('icons/COOL1.gif', "gif.gif")
		src << browse_rsc('icons/JB2.png', "JB.png")
		var/img = "<IMG style=\"width:100%;\" src=\'JB.png\'>"
		var/dat = "<HTML><HEAD><STYLE>hr{border: 1px dashed silver;}body{font-size:14px;background-color:black;color:red;\
		font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY>[img][changelog]</BODY></HTML>"
		src << sound('sound/jbsounds/buttonclick.ogg',volume=80)
		src << browse(dat, "window=jbwindow;size=500x500")

/var/const/DC = "https://discord.gg/y9s2xNT7et"
/var/const/nwhfont = 'icons/font1.ttf'

/mob/verb/cmd_discord()
	set name = "Discord"
	set hidden = 1

	if(!DC)
		src << sound('sound/jbsounds/buttondeny.ogg',volume=80)
		src << "[SRED]No Discord link configured.[_S]"
		return

	src << sound('sound/jbsounds/buttonclick.ogg',volume=80)
	if(alert("This will open your browser.","Discord","Ok","Get Me Outta Here")=="Ok")	src << link(DC)
	src << sound('sound/jbsounds/buttonclick.ogg',volume=80)
	return

/mob/verb/succumb()
	set hidden = 1

	if ((src.health < 0 && src.health > -95.0))
		src.oxyloss += src.health + 200
		src.health = 100 - src.oxyloss - src.toxloss - src.fireloss - src.bruteloss
		src << "[SBLU]You have given up life and succumbed to death.[_S]"

/mob/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1

	if(ismob(mover))
		var/mob/moving_mob = mover
		if ((src.other_mobs && moving_mob.other_mobs))
			return 1
		return (!mover.density || !src.density || src.lying)
	else
		return (!mover.density || !src.density || src.lying)
	return

/mob/Topic(href, href_list)
	if(href_list["mach_close"])
		var/t1 = "window=[href_list["mach_close"]]"
		src.machine = null
		src << browse(null, t1)

	if(href_list["priv_msg"])
		var/mob/M = locate(href_list["priv_msg"])
		if(M)
			if(src.muted)
				src << "You are muted have a nice day"
				return
			if (!ismob(M))	return
			var/t = input("Message:", "Private message to [M.key]")  as text
			if (!t)	return
			if (usr.client && usr.client.holder)
				M << "[SRED]Admin PM from-<b>[key_name(usr, M, 0)]</b>: [t][_S]"
				usr << "[SBLU]Admin PM to-<b>[key_name(M, usr, 1)]</b>: [t][_S]"
			else
				if (M.client && M.client.holder)
					M << "[SBLU]Reply PM from-<b>[key_name(usr, M, 1)]</b>: [t][_S]"
				else
					M << "[SRED]Reply PM from-<b>[key_name(usr, M, 0)]</b>: [t][_S]"
				usr << "[SBLU]Reply PM to-<b>[key_name(M, usr, 0)]</b>: [t][_S]"

			log_admin("PM: [key_name(usr)]->[key_name(M)] : [t]")

			//we don't use message_admins here because the sender/receiver might get it too
			for (var/mob/K in world)
				if(K)
					if(K.client && K.client.holder && K.key != usr.key && K.key != M.key)
						K << "<b><font color='blue'>PM: [key_name(usr, K)]->[key_name(M, K)]:</b> [t]</font>"
	..()
	return

/mob/proc/get_damage()
	return src.health

/mob/MouseDrop(mob/M as mob,src_location,over_location,src_control,over_control,params)
	..()
	if(M != usr) return
	if(usr == src) return
	if(get_dist(usr,src) > 1) return
	if(LinkBlocked(usr.loc,src.loc)) return
	if(src.disguised_as_kumakuro() || isnoise(src)) return
	if(params && "shift" in params2list(params))
		src.show_h_scene_menu(usr)
		return
	src.show_inv(usr)

/atom/movable/Move(NewLoc, direct)
	if (direct & direct - 1)
		if (direct & 1)
			if (direct & 4)
				if (step(src, NORTH))
					step(src, EAST)
				else
					if (step(src, EAST))
						step(src, NORTH)
			else
				if (direct & 8)
					if (step(src, NORTH))
						step(src, WEST)
					else
						if (step(src, WEST))
							step(src, NORTH)
		else
			if (direct & 2)
				if (direct & 4)
					if (step(src, SOUTH))
						step(src, EAST)
					else
						if (step(src, EAST))
							step(src, SOUTH)
				else
					if (direct & 8)
						if (step(src, SOUTH))
							step(src, WEST)
						else
							if (step(src, WEST))
								step(src, SOUTH)
	else
		. = ..()
	return

/atom/movable/verb/pull()
	set name = "Pull"
	set category = null
	set src in oview(1)

	if(ismob(src))
		var/mob/M = src
		if(isgrab(M.l_hand) || isgrab(M.r_hand))	return
		for(var/obj/item/weapon/grab/G in M.grabbed_by)	return
	if (!usr || istype(src, /obj/item/weapon/rc/food/snacks/banana) || istype(src, /obj/item/weapon/soap))	return
	if (isnoise(usr))	return
	if (!src.anchored)
		usr.friendly_approach(src)
		if(usr.pulling != src && ishuman(src) && ishuman(usr))	usr.visible_message("[SBLU][chaticon(usr)] grabs [chaticon(src)]'s hand.[_S]")
		usr.pulling = src
		if(ismob(usr))
			var/mob/M = usr
			if(M.pullin)
				M.pullin.icon_state = "pull[M.pulling ? 1 : 0]"
				M.pullin.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
				if(M.pullin.color)	animate(M.pullin, transform = null, color=null, time = 3, easing = SINE_EASING)
	return

/atom/verb/examine()
	set name = "Examine"
	set category = null
	set src in oview(12)

	if (!usr || usr.blinded || isnoise(src) || (isturf(src) && !src.desc) || (usr.stat && !isghost(usr)))	return
	var/examine_text = (src.desc ? "<BR><I>[src.desc]</I>" : "" )
	if(istype(src,/obj/decal/cleanable/bloodfx) && src.icon_state == "message")
		if(src.icon == 'icons/effects/blood_pink.dmi')	examine_text = "[SMAG][examine_text][_S]"
		else											examine_text = "[SRED][examine_text][_S]"
	if(!ishuman(src)) usr << "<B>This is [chaticon(src, name=1, an=1)].</B>[examine_text]"
	if(!istype(src, /obj/clock))
		usr << sound('sound/jbsounds/examine.ogg', volume=45)
		if(src.desc && isturf(src.loc))	new/obj/maptexttest(src.desc, src, 1, can_hear=list(usr))
	return 1

/* ANIME HIGH HOTKEYS */
/client/North()
	..()

/client/South()
	..()

/client/West()
	..()

/client/East()
	..()

/client/Northeast()
	if(istype(src.mob, /mob/living/carbon))
		src.mob:swap_hand()
	return

/client/Southeast()
	var/obj/item/weapon/W = src.mob.equipped()
	if (W)
		W.attack_self(src.mob)
	return

/client/Southwest()
	if(istype(src.mob, /mob/living/carbon))
		src.mob:toggle_throw_mode()
	return

/client/Northwest()
	src.mob.drop_item_v()
	return

/client/Center()
	if (isobj(src.mob.loc))
		var/obj/O = src.mob.loc
		if (src.mob.canmove)
			return O.relaymove(src.mob, 16)
	return

/client/verb/delete_key_pressed()
	set hidden = 1

	if(src.mob.pulling)	src.mob.pulling = null
	if(src.mob.pullin)
		src.mob.pullin.icon_state = "pull[src.mob.pulling ? 1 : 0]"
		src.mob.pullin.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
		if(src.mob.pullin.color)	animate(src.mob.pullin, transform = null, color=null, time = 3, easing = SINE_EASING)

/client/verb/held()
	set hidden = 1
	set name = "Activate Held Object"
	var/obj/item/W
	if(src.mob.hand)	W = src.mob.l_hand
	else				W = src.mob.r_hand
	if (W)				W.attack_self(src.mob)
	return

/client/verb/a_intent_change(input as text)
	set name = "a-intent"
	set hidden = 1

	if(!src.mob)	return
	if(!iscarbon(src.mob))	return
	var/mob/M = src.mob
	if(M.mind && M.mind.special_role == "Ghoul")	return
	switch(input)
		if("help","disarm","grab","hurt")
			M.a_intent = input
		if("right")
			switch(M.a_intent)
				if("help")		M.a_intent = "disarm"
				if("disarm")	M.a_intent = "hurt"
				if("hurt")		M.a_intent = "grab"
				if("grab")		M.a_intent = "help"
	if(M.a_intent == "hurt")	M.hud_used.action_intent.icon_state = "harm"
	else						M.hud_used.action_intent.icon_state = M.a_intent

/* ANIME HIGH HOTKEYS END */

/client/Move(n, direct)
	if(isghost(src.mob))	return src.mob.Move(n,direct)
	if (src.moving)	return 0
	if (world.time < src.move_delay)
		if(ishuman(mob) && mob:fix_dir)	return
		src.mob.change_dir(direct)
		return
	if (!src.mob)	return
	if (src.mob.stat == 2 || src.mob.monkeyizing)	return

	if (locate(/obj/item/weapon/grab) in src.mob.grabbed_by)
		var/list/grabbing = list(  )
		if (isgrab(src.mob.l_hand))
			var/obj/item/weapon/grab/G = src.mob.l_hand
			grabbing += G.affecting
		if (isgrab(src.mob.r_hand))
			var/obj/item/weapon/grab/G = src.mob.r_hand
			grabbing += G.affecting

		for(var/obj/item/weapon/grab/G in src.mob.grabbed_by)
			for(var/obj/screen/S in src.screen)
				if(src.mob.health <= 0)	continue
				if(S.name == "Resist")
					S.Click()
					src.move_delay += 20
					return
			return

	if (src.mob.canmove)
		if (isturf(src.mob.loc))
			src.move_delay = world.time
			switch(src.mob.m_intent)
				if("run")
					if (src.mob.drowsyness > 0)	src.move_delay += 6
					src.move_delay += 2.2
				if("walk")
					src.move_delay += 4

			src.move_delay += src.mob.movement_delay()

			if (src.mob.restrained())
				for(var/mob/M in range(src.mob, 1))
					if (((M.pulling == src.mob && (!( M.restrained() ) && M.stat == 0)) || locate(/obj/item/weapon/grab, src.mob.grabbed_by.len)))
						src << "[SBLU]You're restrained! You can't move![_S]"
						return 0
			src.moving = 1

			if (src.mob.lying && ishuman(src.mob))
				var/mob/living/carbon/human/H = src.mob
				if(H.organs_bleeding.len)
					if(!istype(H.loc,/turf/unsimulated/floor/pool) && !(locate(/obj/decal/cleanable) in H.loc))
						var/argdir = get_dir(H.loc, get_step(H.loc,direct))
						var/newdir = H.drag_dir | argdir

						if		(argdir == NORTH && newdir == NORTHEAST)	newdir = SOUTHWEST
						else if (argdir == NORTH && newdir == NORTHWEST)	newdir = SOUTHEAST
						else if (argdir == SOUTH && newdir == SOUTHEAST)	newdir = NORTHWEST
						else if (argdir == SOUTH && newdir == SOUTHWEST)	newdir = NORTHEAST

						var/obj/O = new/obj/decal/cleanable/bloodfx(H.loc)
						O.dir = newdir
						H.drag_dir = direct
					for(var/t in H.organs_bleeding)
						if (istype(H.organs_bleeding[t], /datum/organ/external))
							var/datum/organ/external/E = H.organs_bleeding[t]
							if(E.bleeding && prob(40))	E.bleeding()

			if (locate(/obj/item/weapon/grab, src.mob))
				var/list/L = src.mob.ret_grab()
				if (istype(L, /list))
					if (L.len == 2)
						L -= src.mob
						var/mob/M = L[1]
						if ((get_dist(src.mob, M) <= 1 || M.loc == src.mob.loc))
							var/turf/T = src.mob.loc
							. = ..()
							if (isturf(M.loc))
								var/diag = get_dir(src.mob, M)
								if ((diag - 1) & diag)
								else
									diag = null
								if ((get_dist(src.mob, M) > 1 || diag))
									step(M, get_dir(M.loc, T))
					else
						for(var/mob/M in L)
							M.other_mobs = 1
							if (src.mob != M)
								M.animate_movement = 3
						for(var/mob/M in L)
							spawn( 0 )
								step(M, direct)
								return
							spawn( 1 )
								M.other_mobs = null
								M.animate_movement = 2
								return
			else
				if(src.mob.confused)
					step(src.mob, pick(cardinal))
				else
					. = ..()
			src.moving = null
			return .
		else
			if (isobj(src.mob.loc) || ismob(src.mob.loc))
				var/atom/O = src.mob.loc
				if (src.mob.canmove)
					return O.relaymove(src.mob, direct)
	else
		if(src.mob.buckled && istype(src.mob.buckled,/obj/stool/chair))	src.mob.buckled.attack_hand(src.mob)
		else if(!src.mob.paralysis && !src.mob.stunned && !src.mob.resting && src.mob.last_special <= world.time && src.mob.weakened>1)
			for(var/obj/screen/S in src.screen)	if(S.name == "Rest")	S.Click()
		return
	return

/client/New()
	if(findtextEx(src.key, "Telnet @"))
		src << "Sorry, this game does not support Telnet."
		del(src)
	var/isbanned = CheckBan(src)
	if (isbanned)
		log_access("Failed Login: [src] - Banned")
		message_admins("[SBLU]Failed Login: [src] - Banned[_S]")
		alert(src,"You have been banned.\nReason : [isbanned]","Ban","Ok")
		del(src)

	..()

	var/jptxt = "蒸発 美人"
	src << "<CENTER><SPAN style=\"color:red;font-size:xx-large;font-family: 'Northwood High';\">JB High</SPAN></CENTER>\
<CENTER><SPAN style=\"color:grey;letter-spacing: 2px;font-weight:bold;\">[jptxt]</SPAN></CENTER><HR>"


	spawn(10)
		if(istype(src.mob,/mob/new_player) && ticker && master_controller)
			switch(ticker.current_state)
				if(1,2)
					var/L = pick("Processing Geometry","Murdering Students","Moving Desks","Erasing Chalkboards","Cleaning Janitor's Closet",\
	"Cleaning Swimsuits","Trimming Bushes","Adjusting Oni Spawn Chances","Purging Yokai","Scrambling Brains","Poisoning RadioWaves","Building \
	Your Own Nightmare Demise","Increasing <B>[pick("Boys' School","Girl's Academy","Delirium","Distrust")]</B> Chances","Distributing \
	RadioWaves","Lowering [SGRE]Grey Noise[_S] Volume")

					src << "<BR><BR><BR>[SRED]<I>[L]</I><B>...</B>[_S]<BR>\
					[SRED]<I>The stage was prepared in </I><B>[master_controller.startingtime]</B><I> seconds.</I>[_S]<BR>\
					[SBLU]<I>The next theory will begin in approximately</I>[_S] <B>10 minutes</B>[SBLU].[_S]<BR>\
					<I>Set up your</I>[_S] <B>Character</B> [SBLU]<I>and then</I>[_S] <B>declare yourself ready.</B>"
				if(3)
					src << "[SRED]<I>You arrived too late, and now the gates are closed.</I>[_S]<BR>\
					[SRED]<B>Consider yourself lucky.</B>[_S]"
				if(4)
					src << "[SBLU]<B>The game is currently restarting.</B>[_S]<BR>"

	src.authorize()

//new admin bit - Nannek

	if (admins.Find(src.ckey))
		src.holder = new /obj/admins(src)
		src.holder.rank = admins[src.ckey]
		update_admins(admins[src.ckey])


/client/Del()
	spawn(0)	if(src.holder)	del(src.holder)
	return ..()

/mob/proc/updatehealth()
	src.health = 100 - src.oxyloss - src.toxloss - src.fireloss - src.bruteloss

//sort of a legacy burn method for /electrocute, /shock, and the e_chair
/mob/proc/burn_skin(burn_amount)
	if(ishuman(src) && (!src.mutations & 2))
		var/mob/living/carbon/human/H = src
		var/divided_damage = (burn_amount)/(H.organs.len)
		var/datum/organ/external/affecting = null
		var/extradam = 0	//added to when organ is at max dam
		for(var/A in H.organs)
			if(!H.organs[A])	continue
			affecting = H.organs[A]
			if(!istype(affecting, /datum/organ/external))	continue
			if(affecting.take_damage(0, divided_damage+extradam))
				extradam = 0
			else
				extradam += divided_damage
		H.UpdateDamageIcon()
		H.updatehealth()
		return 1

/mob/proc/gib()
	if (isghost(src) || istype(src,/mob/new_player))	return

	src.death(1)

	var/atom/movable/overlay/animation = null
	src.monkeyizing = 1
	src.canmove = 0
	src.icon = null
	src.invisibility = 101
	if(ishuman(src))
		animation = new(src.loc)
		animation.icon_state = "blank"
		animation.icon = 'icons/mob/mob.dmi'
		animation.master = src
		flick("gibbed", animation)

	if (src.client)
		var/mob/newmob = new/mob/dead/observer(src)
		src.client.mob = newmob
		if(src.mind)	src.mind.transfer_to(newmob)
	gibs(src.loc)

	spawn(15)	del(src)

/mob/proc/make_dizzy(var/amount)
	if(!ishuman(src)) // for the moment, only humans get dizzy
		return

	dizziness = min(1000, dizziness + amount)	// store what will be new value
													// clamped to max 1000
	if(dizziness > 100 && !is_dizzy)
		spawn(0)
			dizzy_process()


// dizzy process - wiggles the client's pixel offset over time
// spawned from make_dizzy(), will terminate automatically when dizziness gets <100
// note dizziness decrements automatically in the mob's Life() proc.
/mob/proc/dizzy_process()
	is_dizzy = 1
	while(dizziness > 100)
		if(client)
			var/amplitude = dizziness*(sin(dizziness * 0.044 * world.time) + 1) / 70
			client.pixel_x = amplitude * sin(0.008 * dizziness * world.time)
			client.pixel_y = amplitude * cos(0.008 * dizziness * world.time)

		sleep(1)
	//endwhile - reset the pixel offsets to zero
	is_dizzy = 0
	if(client)
		client.pixel_x = 0
		client.pixel_y = 0

// jitteriness - copy+paste of dizziness

/mob/proc/make_jittery(var/amount)
	if(!ishuman(src)) // for the moment, only humans get dizzy
		return

	jitteriness = min(1000, jitteriness + amount)	// store what will be new value
													// clamped to max 1000
	if(jitteriness > 100 && !is_jittery)	spawn(0)	jittery_process()


// dizzy process - wiggles the client's pixel offset over time
// spawned from make_dizzy(), will terminate automatically when dizziness gets <100
// note dizziness decrements automatically in the mob's Life() proc.
/mob/proc/jittery_process()
	var/old_x = pixel_x
	var/old_y = pixel_y
	is_jittery = 1
	while(jitteriness > 100)
		var/amplitude = min(4, jitteriness / 100)
		set_pix_x_y( rand(-amplitude, amplitude) , rand(-amplitude/3, amplitude/3) )

		sleep(1)
	is_jittery = 0
	set_pix_x_y(old_x, old_y)

/mob/Stat()
	..()

	statpanel("Status")
	if(listed_turf)
		if(get_dist(listed_turf,src) > 1)	listed_turf = null
		else
			statpanel(listed_turf.name,listed_turf.name,listed_turf)
			for(var/atom/A in listed_turf)
				if(A.invisibility > see_invisible || !A.name)	continue
				statpanel(listed_turf.name,A.name,A)

/mob/proc/Weaken(n)
	weakened += n
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(prob(rand(1,n*6)) && ( istype(H.glasses, /obj/item/clothing/glasses/nerd) || istype(H.glasses, /obj/item/clothing/glasses/spiral) \
		 || istype(H.glasses, /obj/item/clothing/glasses/sun) ) )
			var/obj/item/G = H.glasses
			H.visible_message("[SRED]<I>[chaticon(H)]'s [G.name] fall to the floor!</I>[_S]","[SMAG]<I>My [G.name] fell!</I>[_S]")
			H.drop_from_slot(G)
			shake_animation(G)
			playsound(G.loc, pick(G.dropsound), 25)
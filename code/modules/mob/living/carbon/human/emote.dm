/mob/living/carbon/human/emote(var/act)
	var/muzzled = istype(src.wear_mask, /obj/item/weapon/handcuffs/tape)
	var/m_type = 1		// 1 = visible
						// 2 = hearable
	var/icon/mood_image
	var/mood_text = ""
	var/message

	if (src.stat == 2 || !act)	return

	switch(lowertext(act))
		if ("blink","bow","salute","drool","frown","nod","glare","stare","grin","shrug","wink","wave")	message = "[lowertext(act)]s."
		if ("blink_r")		message = "blinks rapidly."
		if ("eyebrow")		message = "raises an eyebrow."
		if ("deathgasp")	message = "draws [his(src)] last breath."
		if ("raise")		message = "raises a hand."
		if ("pale")			message = "goes pale for a second."
		if ("choke")		message = "[(!muzzled) ? "chokes!" : "makes a strong noise."]"
		if ("eyeroll","eyesroll","rolleye","rolleyes")			message = "rolls [his(src)] eyes."
		if ("headshake","headshakes","shakehead","shakeshead")	message = "shakes [his(src)] head."

		if ("tremble","shake","shiver")
			message = "[lowertext(act)]s!"
			shake_animation(src)

		if ("twitch")
			message = "twitches!"
			shake_animation(src)

		if ("clap")
			message = "claps."
			m_type = 2

		if ("mumble")
			message = "mumbles!"
			m_type = 2

		if ("sniff")
			message = "sniffs."
			m_type = 2

		if ("gulp")
			message = "gulps."
			m_type = 2

		if ("faint")
			message = "faints."
			if (!src.paralysis)	src.paralysis += 8

		if ("collapse")
			message = "collapses!"
			if (!src.paralysis)	src.paralysis += 6
			m_type = 2

		if ("moan")
			message = "moans!"
			if(gender == FEMALE)	playsound(loc, (!muzzled ? "moan" : "moangag"), 75)
			m_type = 2

		if ("sneeze")
			message = "[(!muzzled) ? "sneezes" : "makes a strange noise"]."
			m_type = 2

		if ("groan")
			message = "[(!muzzled) ? "groans!" : "makes a loud noise."]"
			m_type = 2

		if ("gasp")
			message = "[(!muzzled) ? "gasps!" : "makes a weak noise."]"
			m_type = 2

		if ("grumble")
			message = "[(!muzzled) ? "grumbles!" : "makes a noise."]"
			m_type = 2

		if ("whimper")
			message = "[(!muzzled) ? "whimpers" : "makes a weak noise"]."
			m_type = 2

		if ("snap")
			message = "snaps [his(src)] fingers."
			playsound(loc, ('sound/jbsounds/fingersnap.ogg'), 75)
			m_type = 2

		if ("giggle","chuckle")
			if(src.disguised_as_kumakuro())
				var/icon/I = icon('icons/obj/JB_objs.dmi',"kumakuro_happy")
				for(var/i=0,i<10,i++) spawn(i*2) if(src) flick(!lying ? I : flip_icon(icon('icons/obj/JB_objs.dmi',"kumakuro_happy")),src)
				playsound(src.loc, 'sound/jbsounds/kumakuro_g.ogg', 40)
			else if(!muzzled && !stat && !paralysis && last_special <= world.time)
				var/S = (gender == FEMALE) ? pick('sound/jbsounds/V/f_giggle1.ogg','sound/jbsounds/V/f_giggle2.ogg',\
'sound/jbsounds/V/f_giggle3.ogg','sound/jbsounds/V/f_giggle4.ogg') : pick('sound/jbsounds/V/m_giggle1.ogg','sound/jbsounds/V/m_giggle2.ogg',\
'sound/jbsounds/V/m_giggle3.ogg','sound/jbsounds/V/m_giggle4.ogg')
				playsound(src.loc, S, 80)
				last_special = world.time + 30
				mood_image = "Happy"
				weak_shake(src)
			message = "[(!muzzled) ? "[lowertext(act)]s!" : "makes a noise."]"
			m_type = 2

		if ("laugh")
			if(src.disguised_as_kumakuro())
				var/icon/I = icon('icons/obj/JB_objs.dmi',"kumakuro_happy")
				for(var/i=0,i<10,i++)	spawn(i*2)	if(src)	flick(!lying ? I : flip_icon(icon('icons/obj/JB_objs.dmi',"kumakuro_happy")),src)
				playsound(src.loc, 'sound/jbsounds/kumakuro_laugh.ogg', 40)
			else if(!muzzled && !stat && !paralysis && last_special <= world.time)
				var/S = pick('sound/jbsounds/V/m_laugh1.ogg','sound/jbsounds/V/m_laugh2.ogg','sound/jbsounds/V/m_laugh3.ogg')
				if(gender == FEMALE)	S = (a_intent == "help") ? 'sound/jbsounds/V/f_laugh1.ogg' : 'sound/jbsounds/V/f_laugh2.ogg'
				playsound(src.loc, S, 80)
				last_special = world.time + 30
				mood_image = "Happy"
				weak_shake(src)
			message = "[(!muzzled) ? "laughs!" : "makes a noise."]"
			m_type = 2

		if ("scream")
			if(!muzzled && !stat && !paralysis && !src.disguised_as_kumakuro() && last_special <= world.time)
				var/S = (gender == FEMALE) ? pick('sound/jbsounds/V/f_scream1.ogg','sound/jbsounds/V/f_scream2.ogg', \
'sound/jbsounds/V/f_scream3.ogg','sound/jbsounds/V/f_scream4.ogg') : pick('sound/jbsounds/V/m_scream1.ogg','sound/jbsounds/V/m_scream2.ogg')
				if(mind && mind.special_role == "Dead Apostle")	S = 'sound/jbsounds/vampire_scream.ogg'
				if(mind && mind.special_role == "Parasite")		S = 'sound/jbsounds/parasite_scream.ogg'
				playsound(src.loc, S, 80)
				last_special = world.time + 30
				if(S != 'sound/jbsounds/vampire_scream.ogg' && S != 'sound/jbsounds/parasite_scream.ogg')
					mood_image = "Shocked"
				shake_animation(src)
			message = "[(!muzzled) ? "screams!" : "makes a very loud noise."]"
			m_type = 2

		if ("cough")
			if(!muzzled && !stat && !paralysis && !src.disguised_as_kumakuro() && last_special <= world.time)
				var/S = (gender == FEMALE) ? 'sound/jbsounds/V/f_cough.ogg' : 'sound/jbsounds/V/m_cough.ogg'
				playsound(src.loc, S, 80)
				last_special = world.time + 30
			message = "[(!muzzled) ? "coughs!" : "makes a strong noise."]"
			m_type = 2

		if ("sigh")
			if(!muzzled && !stat && !paralysis && !src.disguised_as_kumakuro() && last_special <= world.time)
				var/S = (gender == FEMALE) ? pick('sound/jbsounds/V/f_sigh1.ogg','sound/jbsounds/V/f_sigh2.ogg') : \
pick('sound/jbsounds/V/m_sigh1.ogg','sound/jbsounds/V/m_sigh2.ogg')
				playsound(src.loc, S, 80)
				last_special = world.time + 30
				weak_shake(src)
			message = "[(!muzzled) ? "sighs" : "makes a weak noise"]."
			m_type = 2

		if ("neutral")
			message = "looks [pick("unfazed","calm","nonchalant","collected")]."
			mood_text = "Neutral"

		if ("blush","shy")
			message = "blushes."
			mood_image = "Shy"
			mood_text = "Shy"
			playsound(src.loc, 'sound/jbsounds/mood_shy.ogg', 35)

		if ("smile","happy")
			message = "smiles."
			mood_text = "Happy"
			mood_image = "Happy"
			playsound(src.loc, 'sound/jbsounds/mood_happy.ogg', 35)

		if ("shock","shocked")
			message = "looks in disbelief!"
			mood_text = "Shocked"
			mood_image = "Shocked"
			playsound(src.loc, 'sound/jbsounds/mood_shock.ogg', 35)

		if ("cry","sad")
			message = "makes a weak noise. [capitalize(he(src))] frowns."
			if (!muzzled)
				message = "cries."
				mood_text = "Sad"
				mood_image = "Sad"
				playsound(src.loc, 'sound/jbsounds/mood_sad.ogg', 35)
			m_type = 2

		if ("sweat","sweating")
			message = "sweats..."
			mood_text = "Sweating"
			mood_image = "Sweating"
			playsound(src.loc, 'sound/jbsounds/mood_sad.ogg', 35)

		if ("pout","mad")
			message = "pouts!"
			mood_text = "Mad"
			mood_image = "Mad"
			playsound(src.loc, 'sound/jbsounds/mood_mad.ogg', 35)
			m_type = 2

		if ("evil")
			message = "grins wickedly."
			mood_text = "Evil"
			mood_image = "Evil"
			playsound(src.loc, 'sound/jbsounds/mood_mad.ogg', 35)
			m_type = 2

		if ("confused")
			message = "looks confused."
			mood_text = "Confused"
			mood_image = "Confused"
			playsound(src.loc, 'sound/jbsounds/mood_mad.ogg', 35)
			m_type = 2

		if ("nosebleed","excited")
			message = "looks excited!"
			mood_text = "Excited"
			mood_image = "Excited"
			playsound(src.loc, 'sound/jbsounds/mood_mad.ogg', 35)
			m_type = 2

		if ("in love","love","heart","hearts")
			message = "looks [pick("starstruck","head over heels")]!"
			mood_text = "In Love"
			mood_image = "In Love"
			playsound(src.loc, 'sound/jbsounds/mood_shy.ogg', 35)
			m_type = 2

		if ("disbelief")
			message = "blinks audibly."
			mood_text = "Disbelief"
			mood_image = "Disbelief"
			playsound(src.loc, 'sound/jbsounds/mood_disbelief.ogg', 35)
			m_type = 2

		if ("shwing")
			message = "picks [his(src)] nose."
			if(src.glasses)
				message = "pushes [his(src)] [src.glasses.name] up."
				if(src.glasses.icon_state in list("sun", "nerd", "spiral","badass"))
					var/glasses_type = src.glasses.icon_state
					switch(src.glasses.icon_state)	if("nerd", "sun")	glasses_type = "nerd"
					mood_image = "[glasses_type]shwing"
					playsound(src.loc, 'sound/jbsounds/mood_glasses.ogg', 35)

		if ("snore")
			message = "[(!muzzled) ? "snores" : "makes a noise"]."
			mood_text = "Sleepy"
			mood_image = "Sleepy"
			m_type = 2

		if ("yawn","sleepy")
			message = "yawns."
			mood_text = "Sleepy"
			mood_image = "Sleepy"
			playsound(src.loc, 'sound/jbsounds/mood_sad.ogg', 35)
			m_type = 2

		if ("help")
			src << "[SBLU]<BR><B>Default Emotes:</B><BR>	blink / blink_r / bow / salute / choke / clap / drool / eyebrow / chuckle / \
twitch / faint / cough / frown / nod / gasp / deathgasp / giggle / glare / stare / grin / sigh / laugh / mumble / neutral / \
groan / raise / shake / shrug / shiver / pale / tremble / sneeze / sniff / snore / whimper / wink / scream / snap / wave / eyeroll / \
headshake[_S]"
			src << "[SGRN]<BR><B>Special Emotes:</B><BR>	blush / shy / smile / happy / shock / shocked / cry / sad / sweat / sweating / \
pout / mad / evil / confused / nosebleed / excited / shwing / yawn / sleepy / love / hearts / collapse[_S]"
			return

		else
			message = "[act][(text2ascii(copytext(act,-1)) in list(33,42,44,45,46,59,63,126)) ? null : "."]"
			m_type = 2

	var/message_backup = message
	message = "[chaticon(src)][(copytext(act,1,5) == "&#39") ? null : " "][message]"

	if(mood_text && src.mood_icon)	src.mood_icon.icon_state = "mood_[mood_text]"
	if(mood_image)
		src.mood_sprite = mood_image
		src.update_clothing()
		spawn(30)
			if(src)
				src.mood_sprite = ""
				src.update_clothing()

	var/list/heard = list()
	for (var/mob/O in (m_type == 1) ? viewers(src, null) : hearers(src, null))
		O.show_message(message, m_type)
		heard += O

	new/obj/maptexttest(message_backup, src, 1, can_hear=heard)
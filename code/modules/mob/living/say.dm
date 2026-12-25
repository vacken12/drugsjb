/mob/living/say(var/message)
	var/chat_icon = "\icon[src.headicon()] "
	message = trim(say_emphasis(copytext(sanitize(message), 1, MAX_MESSAGE_LEN)))

	if (usr && usr.client)
		var/A = winget(usr, "mainwindow.saybutton", "is-checked")
		if(winget(usr, "mainwindow.hotkey_toggle", "is-checked")=="true")	winset(usr, null, "mainwindow.input.command=\"\"")
		else	winset(usr, "mainwindow.input", (A == "true" ? "command=\"!Say \\\"\"" : "command=\"\""))

	if (!message)	return

	log_say("[src.name]/[src.key] : [message]")

	if (src.muted)	return

	if (src.stat == 2)	return src.say_dead(message)

	// wtf?
	if (src.stat)	return

	// emotes
	if (copytext(message, 1, 2) == "*" && !src.stat)	return src.emote(copytext(message, 2))

	// whispers
	if (copytext(message, 1, 2) == "#" && !src.stat)	return src.whisper(copytext(message, 2))

	var/alt_name = ""
	if (ishuman(src) && src.name != src.real_name)	alt_name = " (as Unknown)"

	// Mute disability
	if (src.sdisabilities & 2)	return

	if (istype(src.wear_mask, /obj/item/weapon/handcuffs/tape))	return

	var/message_range = null

	message = trim(message)

	if (!message)	return

	if (src.stuttering)	message = stutter(message)

	for (var/obj/O in view(message_range, src))	if (O)	O.hear_talk(src, message)

	for (var/obj/item/weapon/phone/P in world)	if(get_dist(src, P) <= 1 && P.calling)	P.speak_into(src, message)

	var/location = get_turf(src)
	var/list/listening = hearers(message_range, location) //hearers(message_range, location)
	if(istype(src.loc,/obj/closet))	for(var/mob/M in src.loc)	listening += M
	listening -= src
	listening += src

	for (var/obj/item/weapon/bug/B in world)	if(B.icon_state == "bug1" && get_dist(src, B) <= 5)	listening |= B


	var/V = (src.disguised_as_kumakuro()) ? " style=\"color:#4038A1\"" : ""

	var/rendered = null

	if (src.mind && src.mind.special_role == "Sleeper" && src.G && !(src.G in listening))	listening += G

	for (var/mob/noise/N in viewers(src))	if( !(N in listening) )	listening += N

	for (var/mob/dead/observer/O in world)
		if(istype(src,/mob/living/carbon/human/lordjb))	continue
		if(!O.global_ghost_ears && !(src in view(O)))	continue
		if(O in listening)								continue
		listening += O

	var/message_backup = message
	var/custom = findtext(message_backup, "*")
	if (custom && custom != length(message_backup) && custom == findlasttext(message_backup, "*"))
		var/comma = (text2ascii(copytext(message_backup, custom-1, custom)) in list(33,44,45,46,58,59,63,126)) ? "" : ","
		message_backup = replacetext(message_backup,"*","[comma]</I> \"")
		message_backup = "<I>[message_backup]\""

	message = src.say_quote(message)

	if (length(listening))
		if (!ishuman(src) || src.hiding_identity() || src.disguised_as_kumakuro())
			rendered = "[chat_icon]<B[V]>[src.name]</B> [message]"
		else
			rendered = "[chat_icon]<B>[src.real_name]</B>[alt_name] [message]"

		for (var/mob/M in listening)
			M.show_message(rendered, 2)
			if(M.client)	M.client.show_image(image('icons/mob/talk.dmi', src, "h[say_test(message)]"), 30)

		for (var/obj/item/weapon/bug/B in listening)	if(B.icon_state == "bug1")	B.msg(src, message)

	playsound(loc, 'sound/jbsounds/talk.ogg', 20, 0)

	new/obj/maptexttest(message_backup, src, can_hear=listening)

mob/proc/headicon(var/X=0)
	if(ishuman(src))
		var/mob/living/carbon/human/H = src

		if(istype(H.head,/obj/item/clothing/head/hood) || H.disguised_as_kumakuro())	return icon('icons/mob/JB_chaticon.dmi',"KURO")
		if(istype(H.wear_mask,/obj/item/clothing/mask/noh))
			var/icon/MM = new('icons/mob/JB_chaticon.dmi',"mask")
			var/icon/MI = new('icons/mob/H_mask.dmi',H.wear_mask.icon_state)
			MI.Crop(8,17, 24,32)
			MM.Blend(MI, ICON_OVERLAY)
			return MM
		if(istype(H,/mob/living/carbon/human/lordjb))	return icon('icons/mob/JB_chaticon.dmi',"JB")
		if(H.mutations & 64 && !X)	return icon('icons/mob/JB_chaticon.dmi',"HUSK")
		if(!H.organs["head"] && !X)	return icon('icons/mob/JB_chaticon.dmi',"?")

		var/G = (mind && mind.special_role == "Ghoul") ? "GHOUL" : ""
		var/icon/I = new('icons/mob/JB_chaticon.dmi',(H.gender == MALE ? "[G]M" : "[G]F"))

		if(H.s_tone >= 0)	I.Blend(rgb( H.s_tone,   H.s_tone,   H.s_tone), ICON_ADD)
		else				I.Blend(rgb(-H.s_tone,  -H.s_tone,  -H.s_tone), ICON_SUBTRACT)

		var/E = (src.mind && src.mind.special_role == "Parasite Hunter" && mutations & 32) ? "hunt" : "eyes"
		var/icon/hair = new('icons/mob/human_face.dmi',H.h_style)
		hair.Crop(8,17, 24,32)
		var/icon/eyes = new('icons/mob/human_face.dmi',E)
		eyes.Crop(8,17, 24,32)

		eyes.Blend(H.e_color, ICON_ADD)
		hair.Blend(H.h_color, ICON_ADD)

		I.Blend(eyes, ICON_OVERLAY)
		I.Blend(hair, ICON_OVERLAY)

		if(H.glasses && H.glasses.slot_flags & SLOT_EYES)
			var/icon/glss = new('icons/mob/H_eyes.dmi',H.glasses.icon_state)
			if(H.glasses.color)		glss.Blend(H.glasses.color, ICON_MULTIPLY)
			glss.Crop(8,17, 24,32)
			I.Blend(glss, ICON_OVERLAY)

		if(H.head && H.head.slot_flags & SLOT_HEAD)
			var/icon/hd = new('icons/mob/head.dmi',H.head.icon_state)
			if(H.h_style == "Dakutei" && H.head.icon_state == "towel")	hd = new('icons/mob/head.dmi',"towelD")
			if(H.head.color)		hd.Blend(H.head.color, ICON_MULTIPLY)
			hd.Crop(8,17, 24,32)
			I.Blend(hd, ICON_OVERLAY)

		if(H.wear_mask)
			var/icon/msk = new('icons/mob/H_mask.dmi',H.wear_mask.icon_state)
			if(H.wear_mask.color)	msk.Blend(H.wear_mask.color, ICON_MULTIPLY)
			msk.Crop(8,17, 24,32)
			I.Blend(msk, ICON_OVERLAY)

		return I
	else return null

proc/chaticon(atom/A, name=0, rn=0, an=0, x=0)
	if(!A)	return
	if(ishuman(A))
		var/mob/living/carbon/human/H = A
		return "\icon[H.headicon(X=x)] <B>[!rn ? H : H.real_name]</B>"
	else if(isghost(A))
		var/mob/dead/observer/O = A
		if(O.corpse && ishuman(O.corpse))	return "\icon[O.corpse.headicon()] <B>[!rn ? O.corpse : O.corpse.real_name]</B>"
		else								return "\icon[icon('icons/mob/JB_chaticon.dmi',"GHOST")] <B>[name ? O.name : O]</B>"
	else if(isnoise(A))
		var/mob/noise/N = A
		var/X = "?"
		if(N.mind)
			switch(N.mind.assigned_role)
				if ("Kuromaru")		X = "KURO"
				if ("Narrator")		X = "D_N"
				if ("Waifu")		X = "D_W"
		return "\icon[icon('icons/mob/JB_chaticon.dmi',X)] <B>[name ? N.name : "The Grey Noise"]</B>"
	else if(istype(A, /obj/item/weapon/storage/pocket))
		return "the [A.name]"
	else return "[an ? "[an(A)] " : ""]\icon[A] <B>[name ? A.name : A]</B>"

proc/his(atom/A)
	if(!A || !istype(A,/atom))	return
	if(A.name in list("Kumakuro","Unknown"))	return "its"
	switch(A.gender)
		if(NEUTER)	return "its"
		if(MALE)	return "his"
		if(FEMALE)	return "her"
		if(PLURAL)	return "their"

proc/him(atom/A)
	if(!A || !istype(A,/atom))	return
	if(A.name in list("Kumakuro","Unknown"))	return "it"
	switch(A.gender)
		if(NEUTER)	return "it"
		if(MALE)	return "him"
		if(FEMALE)	return "her"
		if(PLURAL)	return "them"

proc/himself(atom/A)
	if(!A || !istype(A,/atom))	return
	if(A.name in list("Kumakuro","Unknown"))	return "itself"
	switch(A.gender)
		if(NEUTER)	return "itself"
		if(MALE)	return "himself"
		if(FEMALE)	return "herself"
		if(PLURAL)	return "themselves"

proc/he(atom/A)
	if(!A || !istype(A,/atom))	return
	if(A.name in list("Kumakuro","Unknown"))	return "it"
	switch(A.gender)
		if(NEUTER)	return "it"
		if(MALE)	return "he"
		if(FEMALE)	return "she"
		if(PLURAL)	return "it"

proc/an(atom/A)
	if(!A || !istype(A,/atom))	return
	if(A.gender == PLURAL)	return "some"
	return (copytext(uppertext(A.name), 1, 2) in list("A","E","I","O","U")) ? "an" : "a"

client/proc/show_image(var/image/I, var/duration)
	images += I
	if(mob)	I.alpha = (I.loc in mob.hidden_mobs) ? 0 : 255
	if(duration)	spawn(duration)	if(src && I)	images -= I






/obj/maptexttest
	maptext_height = 64
	maptext_width  = 96
	maptext_y = 32
	maptext_x = -32
	layer = 7
	mouse_opacity = 0.0
	appearance_flags = PIXEL_SCALE|RESET_COLOR
	var/e_col = "#FF0000"
	var/vanishing = 0
	var/mob/emote_hack

	New(var/T, var/atom/movable/M, var/emote=0, var/list/can_hear)
		..()
		var/SPAN = ""
		if(emote && can_hear.len)
			for(var/mob/Z in can_hear)
				emote_hack = Z
				break
		if(istype(M, /atom/movable))
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				if(H.name == H.real_name)	e_col = H.e_color
			else if(isghost(M))
				appearance_flags |= RESET_ALPHA
				alpha = 200
				e_col = "#5C00E6"
			else if(isnoise(M))
				e_col = "grey"
				SPAN = "<SPAN style=\"color:[e_col]; text-align:center; font-weight:bold; text-shadow: 0px 2px 3px red; \
font-family:'Times New Roman',monospace;background-color: background-color: rgba(0, 0, 0, 0.5);\">" // screwy
			else if(istype(M,/obj/decal/cleanable/bloodfx))
				if(emote == 1)	emote = 2
				e_col = (M.icon == 'icons/effects/blood_pink.dmi') ? "magenta" : "red"

			if(M.name == "Kumakuro")	e_col = "#4038A1"

			M.vis_contents += src

		for(var/mob/X in world)
			if( (X.client && !X.client.seeing_runetext) || (can_hear && !(X in can_hear)) )
				if(X.client)
					var/image/I = image("unremovable", src)
					I.name = "unremovable"
					X.client.images += I
					I.override = 1


		for(var/obj/maptexttest/X in M.vis_contents)
			if( (X == src) || (X.emote_hack && !(X.emote_hack in can_hear)) )	continue
			if(istype(M, /obj/kumakuro) && can_hear && can_hear.len == 1)	continue
			X.vanish()

		if(istext(T))
			if(!SPAN)			SPAN = "<SPAN style=\"color:[e_col]; text-align:center; text-shadow: 0px 2px 4px black; \
font-family:'Lucida Console',monospace;background-color: rgba(0, 0, 0, 0.4);\">"
			if(emote==1)		SPAN = "<SPAN style=\"color:#FFFFFF; font-style: italic; text-align:center; font-weight:bold; \
text-shadow: 0px 2px 4px black;font-family:'Courier New',monospace;\">"
			else if(emote==2)	SPAN = "<SPAN style=\"color:[e_col]; font-style: italic; text-align:center; font-weight:bold; \
text-shadow: 0px 2px 4px black;font-family:'Courier New',monospace;\">"
			var/X = length(T)
			var/i = 0

			if(X > 56)
				T = copytext(T, 1, 52)
				T += "…"
				X = 56

			while(i<X)
				var/curr = copytext(T,i+1,i+2)
				var/skip = 0
				if(curr == "<")			skip = 3
				else if(curr == "&")	skip = 4
				i+=skip
				spawn(i*0.65)	if(src)	maptext = "[SPAN][copytext(T,1,i+2)][_S]"
				i++

			spawn(X+24)	if(src)	src.vanish()

	proc/vanish()
		if(!vanishing)
			vanishing = 1
			animate(src, maptext_y = 48, time=6, easing = SINE_EASING)
			animate(src, alpha = 0, time=6, easing = SINE_EASING)
			spawn(6)	if(src)	del(src)
/mob/noise/verb/help()
	set category = "Grey Noise"
	set name = "(HELP)"

	if(!src.H || !src.mind)	return
	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Grey Noise</DIV>You've discovered a way to bypass your incorporeality and directly communicate with this world:<BR>\
[SGRN][H.real_name][_S].<BR><BR>They've functioned, since your first apparition, as an intermediary between this plane and yours.<BR><BR>But \
your lust for power requires more than just one peon.<BR><BR>You hunger for a way to fully materialize into this realm -- and just as you've \
ravaged [his(H)] mind, through blood and destruction you will similarly destroy this realm.<BR><BR><HR><BR>\
<DIV>Influence</DIV>You gain Influence over this realm by successfully claiming the lives of those you've deemed unfit to survive. <I>(- List \
Victims -)</I><BR><BR>This affects your strength alongside [H.real_name]'s, determining how effective your powers are.<BR>After reaching the \
zenith of your Influence, you will become fully visible.<BR>However, you must then act out one final ritual:<BR><BR><HR><BR>\
<DIV>Drawing of the Sigil</DIV>You must inscribe your Sigil on the floor of this school,<BR>which will then act as the altar for your last \
sacrifice."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=greynoisehelp;size=500x500")
	return

/mob/proc/sleeper_help()
	set category = "Sleeper"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Sleeper</DIV>You can't remember how your life was before the noise.<BR>Vague, blurred recollections suggest a happiness \
that betrays your current state. But everytime you get to thinking, foreign whispers fog your thoughts and obscure your memories.<BR><BR>\
You don't mind. You think you're happier this way.<BR><I>The Grey Noise</I> helps you think, it helps you feel.<BR>\
You no longer mind the rumbling in your eardrums, the incessant thoughts of falling into the void. It's all made you \
stronger.<BR><BR>And tonight, <I>The Grey Noise</I> promises you a great ascension if you'll shed blood.<BR><BR><HR><BR>\
<DIV>The Grey Noise</DIV>You don't comprehend it, and perhaps you never will.<BR>However you know it hears your every word just as you hear \
its every whisper no matter how much distance you've once tried to place.<BR><BR>\
<I>The Grey Noise</I> has a list of targets to be snuffed out. These hits are to be carried out by you, the material intermediator.<BR>\
Ask him for guidance and fulfill these objectives.<BR><BR>When executed properly, you and <I>The Grey Noise</I> will grow stronger and more in \
tune with each other. The opposite occurs when claiming an unrelated life, or incorrectly eliminating a target.<BR><BR>With all \
objectives properly fulfilled, and the final sacrifice placed on <I>The Grey Noise</I>'s sigil, you will then be able to<BR><DIV>Awaken.</DIV>"
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=sleeperhelp;size=500x500")
	return

/mob/noise/verb/tell(mob/target as mob in oview(), message as text)
	set category = "Grey Noise"
	set name = "+ Tell +"

	message = trim(copytext(sanitize(message), 1, MAX_MESSAGE_LEN))
	if (!message || !target || src == target)	return
	if (src.H && target == src.H)				return src.say(message, h_tel=1)
	log_say("Grey Noise/[src.key] - Tell - [target]/[target.key] : [message]")

	src << "<B>...</B> <I>[SGRE][message][_S]</I> <B>...</B>"
	src << sound('sound/jbsounds/noise.ogg', volume=20)
	target << "<B>You hear a voice in your head... <I>[message]</I></B>"

	src.verbs -= /mob/noise/verb/tell
	spawn(200/(influence ? influence : 0.8))	src.verbs += /mob/noise/verb/tell

	return

/mob/noise/verb/reroll_targets()
	set category = "Grey Noise"
	set name = "+ New Victims +"
	var/ok = 1

	if(src.mind)
		switch(src.mind.assigned_role)
			if("Kuromaru","Narrator")	for(var/mob/living/carbon/human/A in targets)	if(A.stat != 2)	ok = 0
			if("Fanatic")	for(var/mob/living/carbon/human/A in targets)	if(A.stat != 2 && A.accessory != "MARKED")	ok = 0
			if("Waifu")
				if(targets.len)
					src << "[SRED]<I>There's no need for that.</I>[_S]"
					src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
					return

	if(!ok)
		src << "[SRED]<I>First, deal with all your targets.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
	else
		src.active_target = null
		src.targets.Cut()
		src.new_target(src.max_influence)
		src << "[SGRE]<BR><BR><B><I>The next following Students must be eliminated:</I></B>[_S]"
		src.list_targets()
	return

/mob/noise/verb/list_targets()
	set category = "Grey Noise"
	set name = "+ List Victims +"

	if(src.mind)
		switch(src.mind.assigned_role)
			if("Kuromaru")
				usr << "[SGRE]<B>Order of Kuromaru:</B>[_S]"
				for(var/mob/living/carbon/human/A in targets)
					var/X = "<I>[SRED][chaticon(A, rn=1)][_S] must die at the [SRED]<B>[src.area_targets[src.targets.Find(A)]][_S]</B></I>."
					usr << "	- [A.stat == 2 ? "<S>[X]</S>" : X]"
			if("Narrator")
				usr << "[SGRE]<B>Fragment Chronology:</B>[_S]"
				for(var/mob/living/carbon/human/A in targets)
					var/Y = "first"
					switch(src.targets.Find(A))
						if(2)	Y = "second"
						if(3)	Y = "third"
						if(4)	Y = "fourth"
						if(5)	Y = "fifth"
					if(src.targets.Find(A) == src.max_influence) Y = "last"
					var/X = "<I>[SRED][chaticon(A, rn=1)][_S] must be the [SRED]<B>[Y]</B>[_S] to die</I>."
					usr << "	- [A.stat == 2 ? "<S>[X]</S>" : X]"
			if("Fanatic")
				usr << "[SGRE]<B>Death's Will:</B>[_S]"
				for(var/mob/living/carbon/human/A in targets)
					var/X = "<I>[SRED][chaticon(A, rn=1)][_S] must be slain and have a [SRED]<B>note</B>[_S] left beside [his(A)] body</I>."
					usr << "	- [(A.stat == 2 && A.accessory == "MARKED") ? "<S>[X]</S>" : X]"
			if("Waifu")
				usr << "[SGRE]<B>Misty May's Target:</B>[_S]"
				for(var/mob/living/carbon/human/A in targets)
					var/X = "<I>[SRED][chaticon(A, rn=1)][_S] must be [SRED]<B>killed</B>[_S], [SRED]<B>marked</B>[_S] and \
					[SRED]<B>witnessed</B>[_S]</I>."
					usr << "	- [(A.stat == 2 && A.accessory == "MARKED") ? "<S>[X]</S>" : X]"
	src << sound('sound/jbsounds/buttonhover.ogg', volume=50)

/mob/noise/verb/appear()
	set category = "Grey Noise"
	set name = "+ Appear +"

	if(src.alpha == 255 && !visible_to_sleeper)
		src << "[SGRE]<I>I'm already visible.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return
	visible_to_sleeper = !visible_to_sleeper
	if(src.H && visible_to_sleeper)	src.H << image(icon(icon, icon_state),src)
	src << (visible_to_sleeper ? 'sound/jbsounds/greynoise_appear1.ogg' : 'sound/jbsounds/greynoise_appear2.ogg')
	if(src.loc in view(src.H)) src.H << (visible_to_sleeper ? 'sound/jbsounds/greynoise_appear1.ogg' : 'sound/jbsounds/greynoise_appear2.ogg')

	src.verbs -= /mob/noise/verb/appear
	spawn(100/(influence ? influence : 0.8))	src.verbs += /mob/noise/verb/appear
	return


/mob/noise/verb/recall()
	set category = "Grey Noise"
	set name = "+ Recall +"

	if(src.H && src.loc != src.H.loc)
		if(src.hud_used.alien_view)	flick(icon('icons/mob/screen1.dmi',"heal"),src.hud_used.alien_view)
		src.loc = get_turf(src.H)
		src << 'sound/jbsounds/buttonhover.ogg'

	src.verbs -= /mob/noise/verb/recall
	spawn(400/(influence ? influence : 0.8))	src.verbs += /mob/noise/verb/recall
	return


/* SIGIL */
/obj/decal/sigil
	layer = 2.1
	density = 0
	mouse_opacity = 0
	name = "sigil"
	icon = 'icons/obj/dojo.dmi'
	icon_state = "0"

/mob/noise/proc/draw_sigil()
	set category = "Grey Noise"
	set name = "* DRAW SIGIL *"

	for(var/obj/decal/sigil/S in world)
		if(S.icon_state == "0" && get_dist(src, S) > 0)
			usr << "[SGRE]<I>I must be on the center of the sigil I've already drawn.</I>[_S]"
			return

	if(istype(src.loc.loc,/area/outside) && z == 2)
		usr << "[SGRE]<I>I can't do this here.</I>[_S]"
		return

	for(var/atom/A in range(1,src))
		if(ismob(A))	continue
		if(A.density || istype(A, /obj/decal/bush) || istype(A, /obj/decal/flowers) \
		|| (A.icon_state in list("wall1div","wall1Wdiv","wall1Fdiv")) )
			usr << "[SGRE]<I>I need more space.</I>[_S]"
			return

	for(var/D in list(0, WEST, NORTH, EAST, SOUTH, SOUTHWEST, NORTHWEST, NORTHEAST, SOUTHEAST))
		var/turf/T = get_step(src, D)
		if(locate(/obj/decal/sigil) in T)	continue
		if(!do_after(src, 66))	return
		var/obj/decal/sigil/S = new/obj/decal/sigil(T)
		S.icon_state = "[get_dir(src, T)]"
		if(S.icon_state == "6")
			src.verbs -= /mob/noise/proc/draw_sigil
			src.verbs += /mob/noise/proc/activate_sigil
			src.activate_sigil()
		else if(S.icon_state == "0" && isarea(src.loc.loc))
			var/beforetext =  (istype(src.loc.loc,/area/school/classroom) ? "" : "the ")
			if(isarea(src.loc.loc))	beforetext += (istype(src.loc.loc,/area/outside) ? "Rooftop" : src.loc.loc.name)
			world << "[SRED]<B><I>A rumbling is heard through the school.<BR>It seems to come from [beforetext].</I></B>[_S]"
			world << sound('sound/jbsounds/sigil_draw.ogg', volume=75)
	return

/mob/noise/proc/activate_sigil()
	set category = "Grey Noise"
	set name = "* ACTIVATE SIGIL *"

	var/error_msg = ""

	for(var/obj/decal/sigil/S in world)
		if(S.icon_state == "0" && get_dist(src, S) > 0)
			error_msg += "[SGRE]- I must be on the [SRED]Center[_S] of the sigil.[_S]<BR>"

	for(var/obj/decal/sigil/S in world)
		switch(S.icon_state)
			if("1")
				if(!(locate(/obj/item/weapon/organ/r_arm) in S.loc))
					error_msg += "- The sigil's [SRED]Northern[_S] blade requires a [SRED]<I>Right Arm.</I>[_S]<BR>"
			if("2")
				if(!(locate(/obj/item/weapon/organ/l_arm) in S.loc))
					error_msg += "- The sigil's [SRED]Southern[_S] blade requires a [SRED]<I>Left Arm.</I>[_S]<BR>"

			if("9")
				if(!(locate(/obj/item/weapon/organ/r_leg) in S.loc))
					error_msg += "- The sigil's [SRED]Northwestern[_S] blade requires a [SRED]<I>Right Leg.</I>[_S]<BR>"
			if("10")
				if(!(locate(/obj/item/weapon/organ/l_leg) in S.loc))
					error_msg += "- The sigil's [SRED]Southwestern[_S] blade requires a [SRED]<I>Left Leg.</I>[_S]<BR>"

			if("4")
				if(!(locate(/obj/item/weapon/organ/head) in S.loc))
					error_msg += "- The sigil's [SRED]Eastern[_S] blade requires a [SRED]<I>Head.</I>[_S]<BR>"

			if("0")
				var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in S.loc
				if(!H)
					if(src.active_target)	error_msg += "- The [SRED]Center[_S] of the sigil requires [SRED]<I>[chaticon(active_target, rn=1)]\
					's Torso.</I>[_S]<BR>"
					else					error_msg += "- The [SRED]Center[_S] of the sigil requires a [SRED]<I>Torso.</I>[_S]<BR>"
				else
					if(ishuman(active_target) && active_target != H)
						error_msg += "- The [SRED]Center[_S] of the sigil requires [SRED]<I>[chaticon(active_target, rn=1)]'s \
					Torso.</I>[_S]<BR>"
					for(var/A in list("head","l_arm","r_arm","l_leg","r_leg"))
						if(H.organs[A])
							error_msg += "- The sigil's [SRED]Torso[_S] must have [SRED]<I>No Parts Attached.</I>[_S]<BR>"
							break

	if(error_msg)	// remove ! from (!error_msg) when done testing.
		src << "-----------------<BR>[SGRE][error_msg][_S]-----------------"
		src << sound('sound/jbsounds/buttonhover.ogg', volume=50)
	else
		var/list/L = list()
		var/list/L2 = list()
		world << sound('sound/jbsounds/sigil_activate.ogg', volume=75)

		for(var/obj/decal/sigil/X in range(1,src))
			L += X
			for(var/obj/item/weapon/organ/O in X.loc.contents)
				O.anchored = 1
				L += O

		for(var/turf/T in view(14,src))
			if(istype(T.loc, /area/outside) && T.z != 4)	continue
			if(!(T in L2) && prob(60))	L2.Add(T)

		for(var/atom/movable/S in L)
			animate(S, color="#000000", time=100, easing = SINE_EASING)
			spawn(100)
				animate(S, color="#FF0000", time=20, easing = SINE_EASING)
				animate(S, alpha=0, time=45, easing = SINE_EASING)
				spawn(45)	del(S)

		for(var/obj/light/LIGHT in world)	if(prob(85) && !istype(src.loc.loc,/area/realworld))	spawn(rand(0,32))	LIGHT.broken()

		for(var/obj/sun/S in world)	S.set_light(16, 160, "#080000")

		for(var/mob/M in world)
			if(M.mind && M.client)
				if(M.mind.special_role != "Sleeper" && M.mind.special_role != "Grey Noise")
					M.client.dir = pick(NORTH,WEST,EAST)
					M.denpa_surprise()
					if(ishuman(M))
						var/mob/living/carbon/human/H = M
						H.stat_POW = rand(-900,-100)
						H.stat_HEC = rand(0,3)
						H.stat_STA = rand(-900,-100)
						H.stat_HT  = rand(0,1)
						H.stat_INT = rand(0,999)

		if(clock)	clock.clock_speed = 0

		spawn(90)
			for(var/i=0, i<L2.len, i++)
				spawn(i)
					if(L2.len)
						var/turf/T = pick(L2)
						if(isturf(T))
							var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(T)
							if(G)	G.burn()
							L2.Remove(T)

		if(src.H)
			src.H << "<HR><FONT SIZE=3>[SGRE]<CENTER>YOU CAN NOW AWAKEN, SLEEPER.[_S]</FONT></CENTER><HR>"
			src.H.verbs += /mob/living/carbon/human/proc/awaken_sleeper
			src.verbs -= /mob/noise/proc/activate_sigil
			src.verbs += /mob/noise/proc/laser
	return

/mob/living/carbon/human/proc/awaken_sleeper()
	set category = "Sleeper"
	set name = "- AWAKEN -"

	if(src && src.mind && src.mind.special_role == "Sleeper" && isnoise(G))
		var/mob/living/carbon/human/lordjb/JB = new/mob/living/carbon/human/lordjb(locate(1,1,1))
		for(var/obj/decal/dojo/futon/F in world)
			JB.resting = 1
			JB.loc = F.loc
			break

		world << "[SRED]<FONT SIZE=6><B>THE PRISONER</B> IS NOW ESCAPING</FONT>[_S]"
		src.verbs -= /mob/living/carbon/human/proc/awaken_sleeper
		src.verbs -= /mob/proc/sleeper_help
		resting  = 1
		closeEye = 1
		paralysis += 25
		src << sound('sound/jbsounds/roundstart_sleeper.ogg', repeat = 0, wait = 0, volume = 100)
		src << sound('sound/jbsounds/grey_noise.ogg', repeat = 0, wait = 0, volume = 0, channel = C_GREY)

		if(src.client)
			var/obj/decal/fun_image/X = new/obj/decal/fun_image()
			X.layer = 18.5
			src.client.screen += X

			for(var/i=0, i<=200, i++)
				spawn(i)
					src << output(null, "output")
					src << "<FONT SIZE=8 COLOR=[rgb(rand(0,255),rand(0,255),rand(0,255))]><I>Awaken, Sleeper.</I></FONT>"
					X.transform = ( prob(80) ? null : turn(X.transform, pick(0,90,180,270)) )
					X.color = pick("#FF0000","#FFFFFF","#FFFFFF","#FFFFFF","#FFFFFF","#0000FF")
					X.icon = file("icons/pc/D/[rand(1,41)].jpg")
					if(prob(80))	X.icon = file("icons/pc/D/D/[rand(1,21)].jpg")
					if(i == 200)
						del(X)
						src << output(null, "output")
						src << sound('sound/music/complicated.ogg', repeat = 0, wait = 0, volume = 100, channel = C_AMBIENCE)
						JB.key = src.key
						JB.stat_POW = 12
						JB.stat_HEC = 16
						JB.stat_INT = 9
						JB.stat_STA = 24
						JB.stat_HT  = 8
						JB << "<CENTER>What time is it? When did you stop caring? Your body shakes itself from restless slumber into another \
waking nightmare, as disorientation clings to you groggily. A familiar feeling by now; you guess it's always been the same.<BR><BR>Your head \
throbs and you strain your memory for answers, but you're not sure if you were even asleep at all.<BR><BR>[SRED]You have unlocked the \
<B>JB High Bad End</B>.<BR><BR>Would you like to try again?[_S]</CENTER>"
						playsound(JB.loc, 'sound/jbsounds/grey_noise.ogg', 1)
						spawn(600)	if(clock)	clock.end_round = 1


/mob/noise/proc/laser(mob/target as mob in oview())
	set category = "Grey Noise"
	set name = "* LASER BEAM *"

	for(var/mob/M in oview(src))	if(M != src.H)	flick("flash",M.flash)
	create_beam(src, target, /obj/beam/a_laser/vamp)
	playsound(src.loc, 'sound/jbsounds/vampire_laser.ogg', 75)
	return 1

//###########//
/* NARRATOR  */
//###########//

/mob/noise/proc/narrator_help()
	set category = "Grey Noise"
	set name = "(HELP - NARRATOR)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>The Narrator</DIV>Your appearance is that of an ordinary girl, while your presence resembles a horrific dream.<BR>\
Tonight's events are nothing new, and they are to be reprised exactly as you've dictated;<BR>otherwise, would you really be The Narrator?<BR>\
<BR>When on <B>the Rooftop</B> you will be seen and heard by anybody close by.<BR>Take advantage of this or avoid it.<BR><BR>\
Specializing in deceit and psychological destruction,<BR>your unique powers are as follows:<BR><BR><HR><BR>\
<DIV>Mimic Voice</DIV>Speak aloud through an unsuspecting Student.<BR>48 second cooldown.<BR><BR>\
<DIV>Read Mind</DIV>Tap into someone's memories and thoughts.<BR>200 second cooldown.<BR><BR>\
<DIV>Alter Corpse</DIV>Silently change the identity of a corpse.<BR>400 second cooldown.<BR><BR>\
<DIV>Push Corpse</DIV>Move a corpse in front of you.<BR>10 second cooldown.<BR><BR>\
<I><B>Ability cooldowns get reduced with higher Influence.</B></I>"
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=greynoisehelp;size=500x500")
	return

/mob/noise/proc/mimic_voice(mob/target as mob in oview())
	set name = "- Mimic Voice -"
	set category = "Grey Noise"

	if(ishuman(target))
		var/mob/living/carbon/human/T = target

		var/message = trim(say_emphasis(copytext(sanitize(input(usr,"What will they say?","Mimic Voice",null) as null|text),1,MAX_MESSAGE_LEN)))
		if (!message)	return
		var/message_range = 7
		var/italics = 0

		if (copytext(message, 1, 2) == "*")
			usr << "[SGRE]<I>That would be impossible.</I>[_S]"
			return

		if (copytext(message, 1, 2) == "#")
			message = copytext(message, 2)
			message_range = 1
			italics = 1

		var/list/listening = hearers(message_range, get_turf(T))
		if(istype(T.loc,/obj/closet))	for(var/mob/M in T.loc)	listening += M
		listening -= T	//the target can't hear
		if( !(src in listening) )	listening += src

		var/message_backup = message
		var/rendered = null
		if (listening.len)
			var/message_a = !italics ? src.say_quote(message) : "whispers, \"<I>[message]</I>\""
			rendered = "[chaticon(T)] [message_a]"

			for (var/mob/M in listening)
				M.show_message(rendered, 2)
				if(!italics)
					if(M.client)	M.client.show_image(image('icons/mob/talk.dmi', T, "h[say_test(message)]"), 30)
					M << sound('sound/jbsounds/talk.ogg', volume=20)

		for (var/mob/M in world)
			if (istype(M, /mob/new_player))	continue
			if (isghost(M))
				var/mob/dead/observer/O = M
				if (!O.global_ghost_ears)	continue
			if (M.stat > 1 && !(M in listening))
				M.show_message(rendered, 2)
				listening += M

		new/obj/maptexttest(message_backup, T, italics?2:0, can_hear=listening)

	src.verbs -= /mob/noise/proc/mimic_voice
	spawn(480/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/mimic_voice
	return

/mob/noise/proc/read_memories(mob/target as mob in oview())
	set name = "- Read Mind -"
	set category = "Grey Noise"

	if(ishuman(target))
		var/mob/living/carbon/human/X = target
		if(X.mind && src.mind)
			X.mind.show_memory(usr)
			usr << sound('sound/jbsounds/buttonhover.ogg', volume=50)
		else
			src << "[SGRE]<I>I fail to penetrate [SRED][chaticon(X)][_S]'s mind.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return

	src.verbs -= /mob/noise/proc/read_memories
	spawn(2000/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/read_memories
	return

/mob/noise/proc/change_corpse(mob/target as mob in oview())
	set name = "- Alter Corpse -"
	set category = "Grey Noise"

	if(ishuman(target))
		var/mob/living/carbon/human/X = target

		if(X.stat != 2)
			src << "[SGRE][SRED][chaticon(X)][_S] <I>must be dead.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return

		var/list/L = list()
		for(var/mob/living/carbon/human/D in world)	if(D.absorbed_dna.len)	L += D.absorbed_dna

		if(L.len)
			var/obj/dna_holder/S = input("Select the target identity: ", "Alter Corpse", null) in L

			if (istype(S,/obj/dna_holder))
				X.real_name		= S.name
				X.gender		= S.gender
				if(S.b_size)	X.b_size = S.b_size
				if(S.d_size)	X.d_size = S.d_size

				X.h_style		= S.h_style
				X.s_tone		= S.s_tone

				X.h_color		= S.h_col
				X.e_color		= S.e_col

				X.homeroom		= S.hroom
				X.description	= S.desc

				X.update_body()
				X.update_clothing()
				src << sound('sound/jbsounds/greynoise_husk.ogg', volume=60)
			else return
		else return

	src.verbs -= /mob/noise/proc/change_corpse
	spawn(4000/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/change_corpse
	return

/mob/noise/proc/move_corpse()
	set name = "- Push Corpse -"
	set category = "Grey Noise"


	var/turf/T = get_step(usr, usr.dir)
	var/mob/living/carbon/human/X = locate(/mob/living/carbon/human) in T
	var/obj/decal/teachers_body/S = locate(/obj/decal/teachers_body) in T
	if(!X)	X = locate(/mob/living/carbon/human) in usr.loc
	if(!S)	S = locate(/obj/decal/teachers_body) in usr.loc

	if(X)
		if(X.stat != 2)
			src << "[SGRE][SRED][chaticon(X)][_S] <I>must be dead.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return
		src << sound('sound/jbsounds/greynoise_push.ogg', volume=45)
		if(!step(X,usr.dir))	step_towards(X,src)
		for(var/obj/landmark/L in X.loc)	L.HasEntered(X)
	else if(S)
		src << sound('sound/jbsounds/greynoise_push.ogg', volume=45)
		if(!step(S,usr.dir))	step_towards(S,src)
		for(var/obj/landmark/L in S.loc)	L.HasEntered(S)
	else
		src << "[SGRE]<I>I must have a <B>[SRED]corpse[_S]</B> in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	usr.verbs -= /mob/noise/proc/move_corpse
	spawn(100/(influence ? influence : 0.8))	usr.verbs += /mob/noise/proc/move_corpse

	return

//###########//
/* KUROMARU  */
//###########//

/mob/noise/proc/kuromaru_help()
	set category = "Grey Noise"
	set name = "(HELP - KUROMARU)"

	if(!src.H)	return
	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Kuromaru</DIV>Overseeing JB High has gotten very tedious.<BR>What happened to the bloodshed? The violence?<BR>\
Your puppets aren't as entertaining as before your departure. Thankfully you have [H.real_name] to help you with your return.<BR>\
In your oniocular boredom, you've set up your own rules to make the finale to this Infinitely Repeating Game a bit more fun:\
<BR><I><B>All your victims must die in the exact rooms you've dictated.<BR>You must not let them die any other way.</B></I><BR><BR><HR><BR>\
<DIV>Kuro-Gift</DIV>Summons a useful present. Only usable after a successful kill.<BR>Gets infinite charges at maximum Influence.<BR><BR>\
<DIV>Lock Shift</DIV>Lock or unlock anything in front of you.<BR>600 second cooldown.<BR><BR>\
<DIV>Short Circuit</DIV>Remotely sabotage the breaker.<BR>Very short duration that increases with influence.<BR>400 second cooldown.<BR><BR>\
<DIV>Psychic Gust</DIV>Open any unlocked doors or hatches in front of you.<BR>60 second cooldown.<BR><BR>\
<DIV>Kuromaru Blink</DIV>Obtain the location of any student.<BR>Use again to cancel.<BR>60 second cooldown.<BR><BR>\
<DIV>Kuromaru Eye</DIV>Observe the school's activity through your all-seeing Eye.<BR>60 second cooldown."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=greynoisehelp;size=500x500")
	return

/mob/noise/proc/culp_wep()
	set category = "Grey Noise"
	set name = "- Kuro-Gift -"

	var/list/L = list()

	if(src.influence > 3)	L += list("Katana", "Chainsaw")
	if(src.influence > 2)	L += list("Axe", "Knock-out Pen", "Hypno Pendulum")
	if(src.influence > 1)	L += list("Jerrycan", "Tetrodotoxin", "Chloral Hydrate", "Thermographic Scouter")
	if(src.influence > 0)	L += list("Incinerator Key", "Lockpick", "Full Disguise", "Smoke Bomb")

	if(L.len)
		var/textpath = "/obj/item/weapon/"
		var/pick = input(usr, "Choose a present.", "Kuro-Gift") as null|anything in L

		if(!pick)	return
		else switch(pick)
			if("Katana")				textpath += "twohanded/katana"
			if("Chainsaw")				textpath += "twohanded/chainsaw"
			if("Axe")					textpath += "twohanded/axe"
			if("Knock-out Pen")			textpath += "pen/sleepypen"
			if("Hypno Pendulum")		textpath += "pendulum"
			if("Jerrycan")				textpath += "rc/ketchup/jerrycan"
			if("Tetrodotoxin")			textpath += "rc/glass/bottle/toxin"
			if("Chloral Hydrate")		textpath += "rc/glass/bottle/chloral"
			if("Thermographic Scouter")	textpath =  "/obj/item/clothing/glasses/thermal"
			if("Incinerator Key")		textpath += "incineratorkey"
			if("Full Disguise")			textpath += "storage/briefcase/disguise"
			if("Smoke Bomb")			textpath += "smokebomb"
			if("Lockpick")				textpath += "lockpick"
		var/item_path = text2path(textpath)

		if(ispath(item_path))
			var/obj/item/I = new item_path(src.loc)
			I.alpha = 0
			animate(I, alpha=255, time=20, easing = SINE_EASING)
			for(var/mob/M in viewers(src.loc))	M << sound('sound/jbsounds/greynoise_husk.ogg', volume=60)
		else return

	usr.verbs -= /mob/noise/proc/culp_wep
	if(src.influence >= src.max_influence)	spawn(300)	usr.verbs += /mob/noise/proc/culp_wep
	return

/mob/noise/proc/kuromaru_eye()
	set category = "Grey Noise"
	set name = "- Kuromaru Eye -"

	usr << sound('sound/jbsounds/buttonclick.ogg',volume=80)
	var/list/L = list("Cellar"=1, "1st Floor"=2, "2nd Floor"=3, "Rooftop"=4)
	var/pick = input(usr, "Pick an area.", "Kuromaru Eye") as null|anything in L

	if(pick)
		for(var/obj/cctv/S in world)
			var/old_showing_z = S.showing_z
			S.showing_z = L[pick]
			S.drawmap(usr)
			S.showing_z = old_showing_z

			usr << 'sound/jbsounds/greynoise_kuro.ogg'
			usr.verbs -= /mob/noise/proc/kuromaru_eye
			spawn(600/(influence ? influence : 0.8))	usr.verbs += /mob/noise/proc/kuromaru_eye
	return

/mob/noise/proc/kuromaru_blink()
	set category = "Grey Noise"
	set name = "- Kuromaru Blink -"


	usr << sound('sound/jbsounds/buttonclick.ogg',volume=80)

	var/list/L = list()
	for(var/mob/living/carbon/human/H in world)	if(!istype(H,/mob/living/carbon/human/lordjb))	L.Add(H)
	if(!L.len)	return
	var/mob/pick = input(usr, "Pick a student.", "Kuromaru Blink") as null|anything in L

	if(pick && src.hud_used.druggy)
		if(src.hud_used.druggy)				flick("static2", src.hud_used.druggy)
		spawn(7)	if(src.hud_used.druggy)	flick("blackfadeout", src.hud_used.druggy)
		src << 'sound/jbsounds/static.ogg'
		src.loc = get_turf(pick)

		src.verbs -= /mob/noise/proc/kuromaru_blink
		spawn(600/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/kuromaru_blink
		return

/mob/noise/proc/breaker()
	set category = "Grey Noise"
	set name = "- Short Circuit -"

	for(var/obj/breaker/B in world)
		B.attack_hand(src)
		src << 'sound/jbsounds/greynoise_kuro.ogg'
		break

	for(var/i=0, i<150, i++) spawn(i) if(usr && i >= (50+(influence ? influence*10 : -10)) ) usr << browse(null, "window=breaker;size=600x450")

	src.verbs -= /mob/noise/proc/breaker
	spawn(4000/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/breaker

	return

/mob/noise/proc/open_door()
	set category = "Grey Noise"
	set name = "- Psychic Gust -"

	var/turf/T = get_step(usr, usr.dir)
	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in T
	var/obj/decal/curtains/C = locate(/obj/decal/curtains) in T

	if(D)
		if(D.locked)
			src << "[SGRE]<I>[SRED][chaticon(D)][_S] is locked.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return
		if(D.density)	D.open()
	else if(C && !C.open)
		C.attack_hand()
	else
		src << "[SGRE]<I>I have nothing to open in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	usr.verbs -= /mob/noise/proc/open_door
	spawn(600)	usr.verbs += /mob/noise/proc/open_door

	return

/mob/noise/proc/lock_shift()
	set category = "Grey Noise"
	set name = "- Lock Shift -"

	var/turf/T = get_step(usr, usr.dir)
	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in T
	var/obj/incinerator/I = locate(/obj/incinerator) in T

	if(D)
		if(!D.density)
			src << "[SGRE]<I>[SRED][chaticon(D)][_S] must be closed.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return
		D.locked = !D.locked
		playsound(T, (D.locked ? 'sound/jbsounds/key1.ogg' : 'sound/jbsounds/lockpick.ogg'), 50, 0)
		D.password = (D.locked ? "JBHIGH" : "")
	else if(I)
		I.locked = !I.locked
		playsound(T, (I.locked ? 'sound/jbsounds/key1.ogg' : 'sound/jbsounds/lockpick.ogg'), 50, 0)
	else
		src << "[SGRE]<I>I need a <B>[SRED]door[_S]</B> or the <B>[SRED]incinerator[_S]</B> in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return


	usr.verbs -= /mob/noise/proc/lock_shift
	spawn(6000)	usr.verbs += /mob/noise/proc/lock_shift

	return



//###########//
/* FANATIC  */
//###########//

/mob/noise/proc/fanatic_help()
	set category = "Grey Noise"
	set name = "(HELP - FANATIC)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>The Fanatic</DIV>You don't remember when or how you came here.<BR>You much less remember why; you only know that,<BR>\
you've chosen exactly who needs to die.<BR><BR>You have your own motives. Your own story to tell.<BR>All that matters is that tonight, \
the world will hear it, and<BR>[H.real_name]<BR>will be penning it for you, illustrating your tale beautifully with the blood of the \
unfortunate and the corrupted alike.<BR><BR>You need your voice to be heard,<BR>and you will use your abilities to make sure of it:<BR><BR>\
<HR><BR><DIV>Drain Corpse</DIV>Turns a corpse into a husk.<BR>400 second cooldown.<BR><BR>\
<DIV>Magnetize</DIV>Launches an object towards you.<BR>20 second cooldown.<BR><BR>\
<DIV>Possess Chalkboard</DIV>Write on a chalkboard in front of you.<BR>45 second cooldown.<BR><BR>\
<DIV>Possess Computer</DIV>Turn on or use a school computer.<BR>120 second cooldown.<BR><BR>\
<DIV>Possess Paper</DIV>Write on a piece of paper, or interact with a textbook.<BR>60 second cooldown."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=greynoisehelp;size=500x500")
	return

/mob/noise/proc/write_chalkboard()
	set category = "Grey Noise"
	set name =  "- Possess Chalkboard -"

	var/obj/chalkboard/C = locate(/obj/chalkboard) in get_step(usr, usr.dir)
	if(!C)			C = locate(/obj/chalkboard) in src.loc

	if(C)
		var/t = strip_html_simple(input(src, "What do you wish to write?", "[name]", null) as null|message)
		if(!t || !in_range(C, src))	return
		t = copytext(t,1,MAX_MESSAGE_LEN)
		t = dd_replacetext(t, "\n", "<BR>")
		t = dd_replacetext(t, "\[b\]", "<B>")
		t = dd_replacetext(t, "\[/b\]", "</B>")
		t = dd_replacetext(t, "\[i\]", "<I>")
		t = dd_replacetext(t, "\[/i\]", "</I>")
		t = dd_replacetext(t, "\[u\]", "<U>")
		t = dd_replacetext(t, "\[/u\]", "</U>")
		t = "<font face=calligrapher color=white size=4>[t]</font>"
		C.desc += t
		if(C.icon_state in list("boardL","boardM","boardR")) C.icon_state += "1"
		playsound(C.loc, 'sound/jbsounds/chalkboard_write.ogg', 70, 0)
		log_game("[usr.ckey] wrote \"[t]\" on [C] (X.Y.Z: [C.x].[C.y].[C.z])")
	else
		src << "[SGRE]<I>I need a <B>[SRED]chalkboard[_S]</B> in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	usr.verbs -= /mob/noise/proc/write_chalkboard
	spawn(450)	usr.verbs += /mob/noise/proc/write_chalkboard

	return

/mob/noise/proc/write_paper()
	set category = "Grey Noise"
	set name =  "- Possess Paper -"

	var/obj/item/weapon/paper/P = locate(/obj/item/weapon/paper) in get_step(usr, usr.dir)
	if(!P)					P = locate(/obj/item/weapon/paper) in src.loc

	var/obj/item/weapon/textbook/T = locate(/obj/item/weapon/textbook) in get_step(usr, usr.dir)
	if(!T)	T = locate(/obj/item/weapon/textbook) in src.loc

	if(P)
		P.noise_write(src)
	else if (T)
		T.attack_self(src)
	else
		src << "[SGRE]<I>I need a <B>[SRED]piece of paper[_S]</B> or a <B>[SRED]textbook[_S]</B> in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	usr.verbs -= /mob/noise/proc/write_paper
	spawn(450)	usr.verbs += /mob/noise/proc/write_paper


	return

/mob/noise/proc/use_pc()
	set category = "Grey Noise"
	set name =  "- Possess Computer -"
	var/obj/jbcomputer/C = locate(/obj/jbcomputer) in get_step(usr, usr.dir)
	if(!C)				C = locate(/obj/jbcomputer) in src.loc

	if(C)
		if(C.principal_pc_status)
			src << "[SGRE]<I>I don't need to use <B>[SRED][chaticon(C)][_S]</B>.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return
		if(C.icon_state == "computer")	C.attack_hand(src)
		C.attack_hand(src)
	else
		src << "[SGRE]<I>I need a <B>[SRED]computer[_S]</B> in front of me.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	src.verbs -= /mob/noise/proc/use_pc
	spawn(1200/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/use_pc

	return

/mob/noise/proc/husk_corpse(mob/target as mob in oview())
	set category = "Grey Noise"
	set name =  "- Drain Corpse -"

	if(ishuman(target))
		var/mob/living/carbon/human/X = target

		if(X.stat != 2)
			src << "[SGRE][SRED][chaticon(X)][_S] <I>must be dead.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return

		if(X.mutations & 64)
			src << "[SGRE][SRED][chaticon(X)][_S] <I>is already drained.</I>[_S]"
			src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
			return

		X.mutations |= 64
		X.update_body()
		X.update_clothing()
		src << sound('sound/jbsounds/greynoise_husk.ogg', volume=60)

	src.verbs -= /mob/noise/proc/husk_corpse
	spawn(4000/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/husk_corpse
	return

/mob/noise/proc/magnetize(obj/target as obj in oview())
	set category = "Grey Noise"
	set name =  "- Magnetize -"

	if(target.anchored)
		src << "[SGRE][SRED][chaticon(target)][_S] <I>won't budge.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	var/TR = 7
	var/TS = 2
	if(istype(target,/obj/item))
		var/obj/item/I = target
		TR = I.throw_range
		TS = I.throw_speed

	playsound(src.loc, 'sound/jbsounds/throw.ogg', 50, 0)
	shake_animation(target)
	target.throw_at(src, TR, TS)

	src.verbs -= /mob/noise/proc/magnetize
	spawn(200/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/magnetize

	return



//###########//
/* MISTY MAY */
//###########//

/mob/noise/proc/waifu_help()
	set category = "Grey Noise"
	set name = "(HELP - MISTY MAY)"

	if(!src.H)	return
	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Misty May</DIV>You're [H.real_name]'s Waifu to the end!<BR>You've had enough of all these jerks bullying [him(H)],\
<BR>so tonight you'll finally help [him(H)] deliver justice swiftly, shockingly, and magically~!<BR><BR>\
Those evil DQNs will die one by one, and after that<BR>their bodies must be marked using \"- Mark Corpse -\"!<BR>\
When someone sees the body, they'll become your next target!<BR><BR><HR><BR>\
<DIV>Mark Corpse</DIV>Mark the corpse of your target.<BR><BR>\
<DIV>Magic Missile</DIV>Summon three homing stars that sweep bad guys off their feet!<BR>Unlocked with first kill.<BR>240 second cooldown.\
<BR><BR><DIV>Manic Delusions</DIV>Help [H.real_name] in a pickle! Restore all of [his(H)] energy.<BR>120 second cooldown.<BR><BR>\
<DIV>Merry Delusions</DIV>Heal [H.real_name] with your love!<BR>600 second cooldown.<BR><BR>\
<DIV>Misty Boost</DIV>Temporarily boost [H.real_name]'s attributes!<BR>Duration scales with influence.<BR>360 second cooldown."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=greynoisehelp;size=500x500")
	return

/mob/noise/proc/green_delusions()
	set category = "Grey Noise"
	set name =  "- Merry Delusions -"

	if(src.H.client)
		src.H.oxyloss = 0
		src.H.toxloss = 0

		var/obj/decal/fun_image/X = new/obj/decal/fun_image()
		X.layer = 18.5
		src.H.client.screen += X
		src.H << sound('sound/jbsounds/greynoise_greendelusions.ogg', volume=50)
		src << "[SGRE][SRED][chaticon(src.H)][_S] <I>is healed by your love!</I>[_S]"
		src << sound('sound/jbsounds/greynoise_missile.ogg', volume=35)

		var/list/L = list()
		for(var/mob/living/carbon/human/Y in world)	if(Y != src.H && Y.gender == FEMALE && !(Y in L))	L.Add(Y)

		for(var/i=0, i<=20, i++)
			spawn(i)
				X.transform = ( prob(80) ? null : turn(X.transform, pick(0,90,180,270)) )
				X.color = pick("#00FF00","#FFFFFF","#FFFFFF","#FFFFFF","#FFFFFF","#00FF00")
				X.icon = file("icons/pc/D/D/E[rand(1,10)].jpg")
				if(L.len)	src.H << "[chaticon(pick(L))] says, \"WE LOVE YOU [src.H.key]!\""

				for(var/t in src.H.organs)
					if (istype(src.H.organs[t], /datum/organ/external))
						var/datum/organ/external/E = src.H.organs[t]
						E.heal_damage(ceil(rand(1,7)*(influence ? influence : 0.5)), ceil(rand(1,8)*(influence ? influence : 0.5)))
				src.H.updatehealth()
				src.H.UpdateDamageIcon()
				if(i==20)	del(X)
	else return

	src.verbs -= /mob/noise/proc/green_delusions
	spawn(6000/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/green_delusions

	return

/mob/noise/proc/red_delusions()
	set category = "Grey Noise"
	set name =  "- Manic Delusions -"

	if(src.H)
		src.H.update_energy(5000)
		src.H << sound('sound/jbsounds/greynoise_reddelusions.ogg', volume=50)
		src << "[SGRE][SRED][chaticon(src.H)][_S] <I>is reinvigorated by your love!</I>[_S]"
		src << sound('sound/jbsounds/greynoise_missile.ogg', volume=35)
		if(src.H.client)
			var/obj/decal/fun_image/X = new/obj/decal/fun_image()
			X.layer = 18.5
			src.H.client.screen += X
			for(var/i=0, i<=20, i++)
				spawn(i)
					X.transform = ( prob(80) ? null : turn(X.transform, pick(0,90,180,270)) )
					X.color = pick("#FF0000","#CC0000","#FFFFFF","#560000")
					X.icon = file("icons/pc/D/D/E[rand(1,10)].jpg")
					src.H << "<FONT COLOR=[X.color]><B><I>RUN</I><B></FONT>"
					if(i==20)	del(X)

	src.verbs -= /mob/noise/proc/red_delusions
	spawn(1200/(influence ? influence : 0.8))	src.verbs += /mob/noise/proc/red_delusions

	return

/mob/noise/proc/mark_corpse(mob/target as mob in oview())
	set category = "Grey Noise"
	set name =  "- Mark Corpse -"

	if(ishuman(target))
		var/mob/living/carbon/human/X = target

		if(X != src.active_target || !(X in src.targets) )
			usr << "[SGRE][SRED][chaticon(X)][_S] <I>isn't my Target.</I>[_S]"
			return

		if(X.stat != 2)
			usr << "[SGRE][SRED][chaticon(X)][_S] <I>must be dead.</I>[_S]"
			return

		if(X.accessory == "MARKED")
			usr << "[SGRE][SRED][chaticon(X)][_S]<I>'s corpse is already marked.</I>[_S]"
			return

		X.accessory = "MARKED"
		src << "[SGRE][SRED][chaticon(X)][_S]<I>'s corpse has been [SRED]marked[_S].</I>[_S]"
		src << sound('sound/jbsounds/buttonhover.ogg', volume=50)
	return

/mob/noise/proc/magic_missile()
	set category = "Grey Noise"
	set name =  "- Magic Missile -"

	var/list/targets = list()
	for(var/mob/living/carbon/human/X in view(7,src))	if(!X.stat && X != H)	targets.Add(X)

	if(targets.len)
		playsound(src.loc, 'sound/jbsounds/greynoise_missile.ogg', 60)
		for(var/i=1, i<=3, i++)
			if(targets.len)
				var/mob/M = pick(targets)
				targets.Remove(M)
				create_beam(src, M, /obj/beam/a_laser/magic_missile)
	else
		src << "[SGRE]<I>There aren't any targets nearby.</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
		return

	src.verbs -= /mob/noise/proc/magic_missile
	spawn(2400/(influence ? influence : 0.8))	if(src.influence)	src.verbs += /mob/noise/proc/magic_missile
	return

/obj/beam/a_laser/magic_missile
	name = "magic missile"
	icon_state = "stars"
	life = 30

	Bump(atom/A as mob|obj|turf|area)
		spawn(0)
			if(istype(A, src))	return
			if(A && ishuman(A))
				var/mob/living/carbon/human/H = A
				if(H.mind && H.mind.special_role == "Sleeper")	return
				var/damage = rand(3,21)

				var/dam_zone = pick("chest", "chest", "chest", "groin", "head")
				if (H.organs[dam_zone])
					var/datum/organ/external/affecting = H.organs[dam_zone]
					if (affecting.take_damage(0, damage))	H.UpdateDamageIcon()
					else									H.UpdateDamage()
				H.Weaken(10)
				H.updatehealth()
				playsound(H.loc, 'sound/jbsounds/greynoise_missile2.ogg', 60)
				del(src)
				return

	process()
		if (src.shot_at)
			if(src.life % 3 == 0)	step_towards(src, src.shot_at)
			for(var/mob/M in src.loc)	if(M == shot_at)	src.Bump(M)
		else
			del(src)
			return

		src.life--
		if (src.life <= 0)
			del(src)
			return

		spawn(1)
			src.process()
			return
		return

/mob/noise/proc/stat_boost()
	set category = "Grey Noise"
	set name =  "- Misty Boost -"

	if(src.H && !src.H.stat && !src.H.paralysis)
		var/BST = (3*(src.influence+1))+1
		src.verbs -= /mob/noise/proc/stat_boost

		var/time = 600 * (influence ? influence+1 : 1)

		for(var/A in stats)	src.H.stat_alt(A, BST, time)
		if(src.H.pain)	flick("love",src.H.pain)
		src.H << "[SGRE]<I>You feel [SRED]Misty May[_S]'s love running through your nerves!</I>[_S]"
		src.H << sound('sound/jbsounds/greynoise_stat.ogg', volume=50)
		src << "[SGRE][SRED][chaticon(src.H)][_S]<I>'s attributes soar to the skies with your Magical Girl powers!</I>[_S]"
		src << sound('sound/jbsounds/greynoise_missile.ogg', volume=35)

		spawn(time)	if(src.H)	src.H << "[SGRE]<I>The rush is over!</I>[_S]"

		spawn(3600)	src.verbs += /mob/noise/proc/stat_boost
	return
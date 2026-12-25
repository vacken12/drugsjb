var/list/types = list("Narrator","Fanatic","Kuromaru","Waifu")
/mob/var/mob/noise/G

/datum/game_mode/delirium
	name = "Delirium"
	config_tag = "delirium"

/datum/game_mode/delirium/announce()
	world << "<HR>"

/datum/game_mode/delirium/proc/get_possible_candidates()
	var/list/candidates = list()
	for(var/mob/new_player/P in world)	if (P.client && P.ready)	candidates += P.mind
	return candidates

/datum/game_mode/delirium/pre_setup()
	var/list/possible_candidates = get_possible_candidates()

	var/list/special_roles = list("Grey Noise", "Sleeper")

	if(!possible_candidates.len || possible_candidates.len < special_roles.len)	return 0

	for(var/pick in special_roles)
		var/datum/mind/special_mind = pick(possible_candidates)
		special_mind.special_role = pick

		traitors.Add(special_mind)
		clock.end_round_targets.Add(special_mind)
		special_roles.Remove(pick)
		possible_candidates.Remove(special_mind)
		suspects.Add(special_mind.current.name)

	if(!traitors.len)	return 0
	return 1

/datum/game_mode/delirium/post_setup()
	..()

	for(var/datum/mind/traitor in traitors)
		var/dat = ""

		switch(traitor.special_role)
			if("Grey Noise")
				var/mob/noise/N
				var/mob/living/carbon/human/H
				for(var/datum/mind/T in traitors) if(T.special_role == "Sleeper" && isnoise(traitor.current))
					N = traitor.current
					N.H = T.current
					H = N.H

				traitor.current.make_grey_noise()
				dat += "[SRED]<B>You are THE GREY NOISE.</B><BR>At least, that is how [chaticon(H)] knows you -- a dull droning in [his(H)] \
head.<BR>As you drilled further into [his(H)] brain, you began to take shape, becoming more than a ceaseless tremor. At first, a voice, \
then a form.<BR>[capitalize(he(H))] has the propensity to kill and you will ensure [he(H)] will do it again exactly as you've seen fit in \
order to fulfill your materialization on this plane.<BR><BR>[_S]"
				dat += "[SRED]<B>You appear before [chaticon(H)] as</B> [_S]"

				switch(traitor.assigned_role)
					if("Narrator") dat += "[SRED]<B>a mysterious girl [his(H)] age.</B><BR>You're detached and have no particular care for \
[him(H)] if not for the fact your strongest influence is through [his(H)] brain. Your boundless comprehension sees it fit [he(H)] \
survives and listens carefully to your cryptic predictions and riddles. You know well this world is merely a delusion, and one of many \
fragments. Tease [him(H)] with your knowledge and enjoy the way [he(H)] squirms.<BR><B>You've already seen this Fragment and know \
the answer to this mystery. Ensure [H.real_name] will keep its events in line with reality, as ordered in your list of targets.</B>[_S]"
					if("Fanatic") dat += "[SRED]<B>a story, an endless voice that must be heard.</B><BR>You enjoy striking fear into \
[him(H)] and the others just the same. You speak in cryptic tongues and confusing direction, your voice is psychosis incarnate only coming \
through the clearest when assisting the penning of a new note.<BR><B>See to it that [he(H)] eliminates your targets before \
sunrise, leaving a wonderful calling card at the scene of each murder. Otherwise, what meaning would their deaths have had?</B>[_S]"
					if("Waifu") dat += "[SRED]<B>Misty May, [his(H)] waifu.</B><BR>Bubbly and beautiful, you're an anime girl from a Mahou \
Shoujo come to life. Your 2D charms have naturally left [H.real_name] fully and hopelessly devoted to you and your cause.<BR>As [his(H)] new \
safe haven, you'll fight for [his(H)] happiness by making sure all those DQN jerks and 3DPDs trying to trick [him(H)] don't live to see \
the sunlight.<BR><B>Have [him(H)] kill your target and the next four succeeding witnesses.</B>[_S]"
					if("Kuromaru") dat += "[SRED]<B>Kuromaru, a mysterious dark yokai ever observing the carnage that is JB HIGH</B>,<BR>\
a world you've carefully constructed to entertain yourself in your omniscient tedium. Thousands of your eyes observe every move and savor \
every ounce of pain, pleasure, hardship and fear.<BR>You take an equal pleasure from the suffering of all and live only for entertainment \
and the taboo. You taunt, but you're never mad. This will all go as you planned, as you wanted to see, otherwise you wouldn't be here.<BR><B>\
You know who dies tonight, make sure they know too.<BR>Ensure your Culprit carries out the murders exactly as your theory specifies.</B>[_S]"

			if("Sleeper")
				var/datum/mind/G
				for(var/datum/mind/T in traitors) if(T.special_role == "Grey Noise")
					traitor.current.G = T.current
					G = T

				traitor.current.make_sleeper()
				dat += "[SRED]<B>I am THE SLEEPER.</B><BR>It was around the start of the year when I heard the <B>Grey Noise</B>.<BR>\
A low distant noise like radio static or gentle lapping of waves against the shore. I've long stopped rationalizing its physical source, \
figuring it a hallucination. Since then deep sleep has eluded me, and I drift in and out thinking I'm in a dream only for \
the scene before me to be real.<BR><BR>\
My own memories are being blurred by the <B>Grey Noise</B> as if the world itself is slowly retreating from me, and yet paradoxically as if \
the boundary separating me from the world is dissolving. I faintly recall disobeying the <B>Grey Noise</B>, how pointless -- it only made \
things worse.<BR><BR>These people, this school. It's all just a charade. But I know the <B>Grey Noise</B> will help me. The <B>Grey Noise</B> \
will listen. The <B>Grey Noise</B> is the only thing that cares. The only thing I can trust.<BR><BR>\
Now I understand the <B>Grey Noise</B> to be [_S]"
				switch(G.assigned_role)
					if("Narrator") dat += "[SRED]<B>a bizarre loner girl from my school.</B><BR>\
I've never seen her, but she knows me. Not just me- She knows everything. She carelessly sews tales of my fate and prods at my fractured mind \
with riddles. She's terrifying, but she's not from this world. She must be from the <B><I>real</I></B> world, and I think she's willing to \
guide me there... But only if I stick to her story.[_S]"
					if("Fanatic") dat += "[SRED]<B>something I could never comprehend.</B><BR>\
He drives me to do insane things. Terrible things. I've left traces of him throughout this world: Paper. I need paper. His messages have \
began helping me understand where I truly am.[_S]"
					if("Waifu") dat += "[SRED]<B>Misty May, my beautiful Waifu.</B><BR>\
The <B>Grey Noise</B> began as I isolated myself, and she appeared from the screen to save me. No 3D girl could compare to her love. She \
leads me from temptation and towards the truth. I own all of her figures - though I can't go home to confirm this fact. If I follow her I \
can uncover the truth behind this false world.[_S]"
					if("Kuromaru") dat += "[SRED]<B>Kuromaru, the Overseer of this realm.</B><BR>\
He's trapped me here for his entertainment. I'm forced to obey, act as his pawn. If I move the way he desires eventually this will all end, \
right? He'll grow bored and toss me out, I'll be free. For now I need only act as his culprit, if I can get away with this he'll be \
done with me.[_S]"

		traitor.store_memory("[dat]<HR>")
		traitor.current << dat
		traitor.current << "[SBLU]<I>(Use the <B>(HELP)</B> Command in the <B>[traitor.special_role]</B> Tab for tips.)</I>[_S]"

/mob/proc/denpa_s()
	var/list/L = list()
	for(var/obj/decal/teachers_body/T   in view(src))					L.Add(T)
	for(var/obj/decal/cleanable/blood/B in view(src))					L.Add(B)
	for(var/mob/living/carbon/human/H   in view(src))	if(H != src)	L.Add(H)

	if(L.len)
		var/atom/A = pick(L)
		var/msg = pick(dd_file2list("config/supernaturalquotes.txt"))
		if(ishuman(A))
			var/mob/living/carbon/human/H = A
			if(H.stat)	msg = pick(dd_file2list("config/studentquotes.txt"))
		src.show_message("[chaticon(A)] says, \"[msg]\"", 2)
		if(src.client)	src.client.show_image(image('icons/mob/talk.dmi', A, "h[say_test(msg)]"), 30)
		src << sound('sound/jbsounds/talk.ogg', volume=20/rand(2,6) )
		new/obj/maptexttest(msg, A, can_hear=list(src))
		return 1
	return


/mob/proc/make_sleeper()
	if(src && src.mind)	src.mind.special_role = "Sleeper"
	src.verbs += /mob/proc/sleeper_help
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.G)
			var/stat_boost = floor(H.G.max_influence*1.5)
			for(var/A in stats)	H.stat_alt(A, stat_boost)
		H.hall_cha += 0.25
		H << sound('sound/jbsounds/grey_noise.ogg', repeat=1, wait=0, volume=10, channel=C_GREY)

/mob/proc/make_grey_noise()
	if(src && client && client.screen)	client.screen.Cut()
	src << sound('sound/jbsounds/grey_noise.ogg', repeat=1, wait=0, volume=10, channel=C_GREY)

	if(src && src.mind)
		src.mind.special_role = "Grey Noise"
		src.mind.assigned_role = pick(types)
		src.icon_state = src.mind.assigned_role
		switch(src.mind.assigned_role)
			if("Kuromaru")	src.name = "Kuromaru"
			if("Narrator")	src.name = "The Narrator"
			if("Fanatic")	src.name = "The Fanatic"
			if("Waifu")		src.name = "Misty May"
		src.real_name = src.name

	if(isnoise(src))
		var/mob/noise/N = src
		N.get_powers()
		N.loc = N.H.loc
		var/num_targets = (src.mind.assigned_role == "Waifu") ? 1 : N.max_influence
		N.new_target(num_targets)

		if(src && src.mind && src.mind.assigned_role == "Kuromaru")
			var/list/L = list()
			for(var/area/A in world)	if( !(A.name in list("Space","Outside","start area","Cellar","1F","2F","?") ) )	L |= (A.name)
			for(var/i=1 to N.targets.len)
				var/p = pick(L)
				N.area_targets.Add(p)
				L.Remove(p)

	sight |= SEE_MOBS

/mob/noise
	name = "GREY NOISE"
	icon = 'icons/mob/delirium.dmi'
	icon_state = "Narrator"
	desc = "What in the world?"
	anchored = 1.0
	density = 0.0
	mouse_opacity = 0
	layer = MOB_LAYER
	alpha = 80
	invisibility = INVISIBILITY_GREYNOISE
	see_invisible = SEE_INVISIBLE_LIVING
	vis_flags = VIS_HIDE
	a_intent = "hurt"
	m_intent = "run"
	var/visible_to_sleeper = 0
	var/mob/living/carbon/human/H
	var/mob/living/carbon/human/active_target
	var/list/mob/living/carbon/human/targets = list()
	var/list/area_targets = list()
	var/influence = 0.0
	var/max_influence = 5

/obj/hud/proc/noise_hud()
	src.druggy = new src.h_type( src )
	src.druggy.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.druggy.icon = 'icons/mob/screen1.dmi'
	src.druggy.icon_state = "grain"
	src.druggy.layer = 13
	src.druggy.mouse_opacity = 0

	src.g_dither = new src.h_type( src )
	src.g_dither.screen_loc = "WEST,SOUTH"
	src.g_dither.icon = 'icons/mob/hide.dmi'
	src.g_dither.icon_state = "greynoise"
	src.g_dither.layer = 14
	src.g_dither.mouse_opacity = 0

	src.alien_view = new src.h_type( src )
	src.alien_view.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.alien_view.icon = 'icons/turf/JB1.dmi'
	src.alien_view.icon_state = "bg"
	src.alien_view.layer = BACKGROUND_LAYER
	src.alien_view.mouse_opacity = 0
	return

/mob/noise/Life()
	if(src.H && src.H.client)
		for(var/image/I in H.client.images)
			if(I.loc == src && I.layer != 4.1)
				H.client.images.Remove(I)
		if(src.visible_to_sleeper)
			H << image(src, src, layer=src.layer)
			if(vis_contents.len)	for(var/atom/A in vis_contents)	H << image(A, src, layer=A.layer)

	if(src.client)
		if(prob(40))
			animate(src.hud_used.g_dither, transform = matrix()*1.01, time = 15, easing = BACK_EASING)
			spawn(20) if(src && src.hud_used)	animate(src.hud_used.g_dither, transform = null, time = 15, easing = CIRCULAR_EASING)
		src.client.screen += src.hud_used.druggy
		src.client.screen += src.hud_used.g_dither
		src.client.screen += src.hud_used.alien_view
		src.invisibility = (influence == max_influence || (mind && mind.assigned_role == "Narrator" && z == 4)) ? INVISIBILITY_VIS : INVISIBILITY_GREYNOISE
		var/X = (src.visible_to_sleeper || src.invisibility == INVISIBILITY_VIS) ? 255 : 80
		if (src.alpha != X)	animate(src, alpha=X, time=15, easing = SINE_EASING)
	return

/mob/noise/movement_delay()
	return -1

/mob/noise/show_inv(mob/user as mob)
	return

/mob/noise/show_h_scene_menu(mob/user as mob)
	return

/mob/noise/say(var/message, var/h_tel=0)
	message = trim(say_emphasis(copytext(sanitize(message), 1, MAX_MESSAGE_LEN)))

	if (!message)	return
	log_say("Grey Noise/[src.key] : [message]")

	var/list/L = list(src, src.H)
	if(!h_tel && src.invisibility == INVISIBILITY_VIS) for(var/mob/M in viewers(7, src)) if( !(M in L) ) L.Add(M)

	if(L.len)
		if (copytext(message, 1, 2) == "*")
			var/act = copytext(message, 2)
			for(var/A in L)
				A << "[chaticon(src)][(copytext(act,1,5) == "&#39") ? null : " "][act][(text2ascii(copytext(act,-1)) in list(33,42,44,45,46,59,63,126)) ? null : "."]"
				A << sound('sound/jbsounds/noise.ogg', volume=20)
			new/obj/maptexttest(act, src, 1, can_hear=L)
			return
		for(var/mob/A in L)
			A << (A == src ? "<B>...</B> <I>[SGRE][message][_S]</I> <B>...</B>" : "[chaticon(src)] tells you, <I>\"[SGRE][message][_S]\"</I>")
			A << sound('sound/jbsounds/noise.ogg', volume=20)
			if(A == src || (A != src && src.alpha == 255) )
				if(A.client)	A.client.show_image(image('icons/mob/talk.dmi', src, "h[say_test(message)]", layer+0.1), 30)
	else	src << "<I>Nobody seems to listen.</I>"

	new/obj/maptexttest(message, src, can_hear=L)

/mob/noise/proc/new_target(n, op)
	if(isnum(n) && src.influence < src.max_influence)
		var/list/potential_targets = list()
		for(var/mob/living/carbon/human/H in world)
			if( !(H in targets) && !(H in potential_targets) && !(H.mind && H.mind.special_role) && !H.stat)	potential_targets.Add(H)

		for(var/i=1 to n)
			if(potential_targets.len)
				var/p = pick(potential_targets)
				if(isnum(op))	targets.Insert(op, p)
				else			targets.Add(p)
				potential_targets.Remove(p)
				if(!active_target)	active_target = p

/mob/noise/proc/influence(n)
	if(isnum(n) & src.influence < src.max_influence)
		src.influence += n
		if(n > 0)
			src << "[SGRE]<B><I>My influence over this realm grows stronger.</I></B>[_S]"
			if(src.mind && src.mind.assigned_role == "Kuromaru")	src.verbs += /mob/noise/proc/culp_wep
			if(src.influence == 1 && src.mind && src.mind.assigned_role == "Waifu")	src.verbs += /mob/noise/proc/magic_missile
			if(src.influence == src.max_influence)
				src.active_target = null
				src.targets.Cut()

				for(var/mob/living/carbon/human/H in world)
					var/list/potential_targets = list()
					if( !(H in potential_targets) && !(H.mind && H.mind.special_role) && !H.stat)	potential_targets.Add(H)
					if(potential_targets.len)	src.active_target = pick(potential_targets)
				var/a = (src.active_target) ? "[chaticon(src.active_target, rn=1)]'s" : "a"

				src << sound('sound/jbsounds/roundstart_accomplice.ogg', repeat = 0, wait = 0, volume = 100, channel = C_COMBAT)
				src << "<HR>[SRED]<B><I>With your last victim's demise, the veil separating you from this realm is completely shattered.<BR>\
However, becoming a physical entity in this plane of existence is merely the first step in fulfilling your materialization.<BR>\
To truly claim this reality as your own, [SGRE]you must draw and activate your Sigil[_S], with [a] limbless cadaver for the sacrifice.<BR>\
[SGRE][chaticon(src.H)][_S]'s aid will prove crucial in this final step.<BR>Only then will you two finally swap places.</I></B>[_S]<HR>"

				src.verbs += /mob/noise/proc/draw_sigil
				src.verbs -= /mob/noise/verb/appear
				src.verbs -= /mob/noise/verb/list_targets
				src.verbs -= /mob/noise/verb/reroll_targets
			else
				src << sound('sound/jbsounds/sleeper.ogg', repeat = 0, wait = 0, volume = 100, channel = C_ADMIN)
			if(src.H)
				if(src.H.hud_used.alien_view)	flick("love",src.H.hud_used.alien_view)
				src.H << "[SGRE]<B><I>[chaticon(src)]'s increasing power spreads through your nerves.</I></B>[_S]"
				src.H << sound('sound/jbsounds/sleeper.ogg', repeat = 0, wait = 0, volume = 100, channel = C_ADMIN)
				for(var/A in stats)	H.stat_alt(A, src.max_influence)
		else if(n < 0)
			src << "[SGRE]<B><I>This diminishes my influence over this realm.</I></B>[_S]"
			src << sound('sound/jbsounds/sleeper2.ogg', repeat = 0, wait = 0, volume = 100, channel = C_ADMIN)
			if(src.H)
				src.H.denpa_surprise()
				src.H << "[SGRE]<B><I>[chaticon(src)]'s loss of power weakens you with a splitting headache.</I></B>[_S]"
				src.H << sound('sound/jbsounds/sleeper2.ogg', repeat = 0, wait = 0, volume = 100, channel = C_ADMIN)
				for(var/A in stats)	H.stat_alt(A, src.max_influence*-1)
	return

/mob/noise/proc/get_powers()
	if(src && src.mind)
		switch(src.mind.assigned_role)
			if("Kuromaru")
				src.verbs += /mob/noise/proc/kuromaru_help
				src.verbs += /mob/noise/proc/kuromaru_eye
				src.verbs += /mob/noise/proc/kuromaru_blink
				src.verbs += /mob/noise/proc/breaker
				src.verbs += /mob/noise/proc/open_door
				src.verbs += /mob/noise/proc/lock_shift
			if("Narrator")
				src.verbs += /mob/noise/proc/narrator_help
				src.verbs += /mob/noise/proc/mimic_voice
				src.verbs += /mob/noise/proc/read_memories
				src.verbs += /mob/noise/proc/change_corpse
				src.verbs += /mob/noise/proc/move_corpse
			if("Fanatic")
				src.verbs += /mob/noise/proc/fanatic_help
				src.verbs += /mob/noise/proc/write_chalkboard
				src.verbs += /mob/noise/proc/write_paper
				src.verbs += /mob/noise/proc/use_pc
				src.verbs += /mob/noise/proc/husk_corpse
				src.verbs += /mob/noise/proc/magnetize
			if("Waifu")
				src.verbs += /mob/noise/proc/waifu_help
				src.verbs += /mob/noise/proc/green_delusions
				src.verbs += /mob/noise/proc/red_delusions
				src.verbs += /mob/noise/proc/mark_corpse
				src.verbs += /mob/noise/proc/stat_boost

////////////////
/obj/overlay/sleeper
	name = ""
	icon = 'icons/mob/delirium.dmi'
	desc = "What in the world?"
	density = 0
	opacity = 0
	mouse_opacity = 0
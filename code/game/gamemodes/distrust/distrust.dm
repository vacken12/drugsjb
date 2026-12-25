var/list/sleeping_mobs = list()

/datum/game_mode/distrust
	name = "Distrust"
	config_tag = "distrust"

/datum/game_mode/distrust/announce()
	world << "<HR>"

/datum/game_mode/distrust/proc/get_possible_candidates()
	var/list/candidates = list()
	for(var/mob/new_player/P in world)	if (P.client && P.ready)	candidates += P.mind
	return candidates

/datum/game_mode/distrust/pre_setup()
	var/list/possible_candidates = get_possible_candidates()

	if(!possible_candidates.len || possible_candidates.len < 1)	return 0

	for(var/turf/T in block(locate(9, 49, 2), locate(25, 57, 2)))	new/obj/landmark/start/distrust(T)

	var/datum/mind/special_mind = pick(possible_candidates)

	special_mind.special_role = "Mastermind"
	traitors.Add(special_mind)
	suspects.Add(special_mind.current.name)
	return 1

/datum/game_mode/distrust/post_setup()
	..()

	set_up_gym()

	for(var/datum/mind/traitor in traitors)
		if(traitor.special_role == "Mastermind")
			var/dat = "[SRED]<B>You are the Mastermind.</B><BR>\
For years, you broke your back studying, earning the best grades in your class - with nothing to show for it. Your intelligence has earned \
you nothing but pathetic obscurity. With the school year nearly over, you've decided to finally enact your plan to get the recognition you \
deserve.<BR><BR>\
With supernatural aid from the yokai <B>Kumakuro</B>, you've carefully orchestrated a game of <B>Ultimate Distrust</B>. You've pieced \
together all the mechanisms to rig the school into the perfect playing board for your twisted game; and tonight you will watch the pawns \
gamble with life under your conditions.<BR><BR>\
The gymnasium was perfectly trapped and your schoolmates seized. By the crowning dawn, only few will stand. Taking in <B>Chaos</B>, you \
breathe out <B>Despair</B>. Breathing out <B>Despair</B>, you manifest <B>Distrust</B>.[_S]"
			clock.end_round_targets.Add(traitor)
			traitor.store_memory("[dat]<HR>")
			traitor.current << dat
			traitor.current << "[SBLU]<I>(Use the <B>(HELP)</B> Command in the <B>[traitor.special_role]</B> Tab for tips.)</I>[_S]"
			traitor.current.become_mastermind()

/mob/proc/become_mastermind()
	if(src.mind && src.mind.special_role != "Mastermind")	src.mind.special_role = "Mastermind"
	src.verbs += /mob/proc/mastermind_speech
	src.verbs += /mob/proc/mastermind_disguise
	src.verbs += /mob/proc/mastermind_cameras
	src.verbs += /mob/proc/mastermind_eyes
	src.verbs += /mob/proc/mastermind_teleport
	src.verbs += /mob/proc/mastermind_announcement
	src.verbs += /mob/proc/mastermind_lock
	src.verbs += /mob/proc/mastermind_help
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		H.stat_alt("INT", 5)

/datum/game_mode/distrust/proc/set_up_gym()
	for(var/turf/T in block(locate(25, 49, 2), locate(25, 50, 2)))
		if(T.icon_state == "AH_F13")	T.icon_state = "AH_F6"
		var/obj/O = new/obj/window/decoration/handrail(T)
		O.dir = EAST

	for(var/obj/wall_transparent/W in range(7,locate(17,52,2)))
		if(W.y == 48 && W.x > 15 && W.x < 19)	continue
		W.alpha = 255
		W.density = 1
		W.set_opacity(1)
		var/obj/window/W2 = locate(/obj/window) in get_step(W,SOUTH)
		if(W2)
			if(isturf(W2.loc))
				var/turf/T = W2.loc
				T.icon = 'icons/turf/JB1.dmi'
				T.icon_state = "wall2"
				T.name = "wall"
				T.density = 1
				T.layer = 7.1
			W2.icon_state = "window_broken"
			del(W2)

	for(var/obj/item/weapon/basketball/B in world)	del(B)
	for(var/obj/decal/basketballhoop/BH in world)	del(BH)
	for(var/obj/decal/basketballpole/BP in world)	del(BP)
	for(var/obj/window/decoration/handrail/H in world)	if(H.dir == SOUTH && H.loc.loc.name == "Gym")	del(H)

	toggle_lock_gym_doors(1)

proc/toggle_lock_gym_doors(N)
	for(var/obj/machinery/door/unpowered/D in range(1,locate(17,47,2)))
		D.locked = N
		if(N == 0 && D.density)	D.open()

	if(N == 0)
		for(var/area/school/gym/G in world)	G.name = "Gym..?"
		for(var/mob/M in world)	if(M.loc && istype(M.loc.loc,/area/school/gym))	M.loc.loc.Entered(M)

var/obj/kumakuro/KK = null
/obj/kumakuro
	name = "Kumakuro"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "kumakuro"
	desc = "A cute mascot character that you think you saw hanging off a classmates' bag before..."
	var/explaining = 0.0

	New()
		..()
		if(!KK)
			KK = src
			src.begin_cutscene()

	Del()
		if(KK == src)
			if(KK.explaining)	return
			if(ticker && ticker.mode && ticker.mode.traitors.len)
				for(var/datum/mind/M in ticker.mode.traitors)
					if(M.current && (locate(/mob/proc/mastermind_speech) in M.current.verbs))	M.current.verbs -= /mob/proc/mastermind_speech
			KK = null
		..()

/obj/kumakuro/proc/begin_cutscene()
	icon_state = null
	for(var/mob/M in view(20,src))
		M << "[SRED]<I>You hear a voice coming from the stage...</I>[_S]"
		M << sound('sound/jbsounds/kumakuro_start.ogg', volume=60)
		spawn(70)	M << sound('sound/music/kumakuro.ogg', volume=40)
	sleep(70)
	playsound(src.loc, 'sound/jbsounds/kuromarusummon.ogg', 55)
	flick("kumakuro_summon",src)
	icon_state = initial(icon_state)
	src.dir = WEST
	sleep(10)
	explaining = 1.0
	say("HAHAHAHAH! Goooood evening, groggy little students!",'sound/jbsounds/kumakuro_laugh.ogg')
	icon_state = "kumakuro_happy"
	spin_animation(4)
	sleep(rand(60,100))
	say("Now now, there's no need to look at me like that! I'll explain everything! Just don't interrupt, now! And get off from the doors!!")
	sleep(rand(60,70))
	say("Now, I believe you're all asking yourselves, 'why am I here'?",'sound/jbsounds/kumakuro_ahem.ogg')
	icon_state = "kumakuro_hmm"
	sleep(rand(60,85))
	say("Simply put, every game needs its players! This is why the Mastermind has enrolled each one of you into an exciting new game!")
	sleep(rand(70,120))
	say("Don't worry, this game is a delightfully simple one! I'm sure even the dullards in the back will understand the rules. \
<B>The game will run from 6 PM to 6 AM</B>, and the objective is to <B>Survive</B>.")
	sleep(rand(90,120))
	say("Yes, survive! Now, with enough cooperation that should be no issue. But where's the fun in that? That is why the Mastermind put \
a key rule in place: <B>By 5 AM, you must have claimed exactly one life.</B> The Mastermind, who will play amongst you, is completely exempt \
from this rule. <B>If they die before the game's conclusion, the rule is nulled!</B>")
	sleep(rand(90,140))
	say("<I>One life; no more, no less!</I> Like a perfectly measured dose of poison! Your kills will be tracked in the <B>collars</B> \
wrapped around your necks. <B>Break that simple rule, and the collar will self destruct!</B>")
	sleep(rand(100,140))
	say("Easy, isn't it?! If everyone participates, half of you will survive! Sounds perfectly fair to me!",'sound/jbsounds/kumakuro_g.ogg')
	spin_animation(4)
	icon_state = "kumakuro_happy"
	sleep(rand(90,100))
	say("Now then, I'll give you all a minute or two to shut those slacked jaws of yours and start thinking about your strategies. Any dumb \
questions gotta be asked quick, 'cause I got a date soon!",'sound/jbsounds/kumakuro_nowthen.ogg')
	sleep(rand(450,800))
	say("Right, time's up. Sharpen those instincts, because first period starts ...")
	icon_state = "kumakuro_hmm"
	sleep(rand(20,50))
	say("<B>NOW!</B>",'sound/jbsounds/kumakuro_thrills.ogg')
	flick("kumakuro_dismiss",src)
	icon_state = null
	sleep(rand(10,20))
	toggle_lock_gym_doors(0)
	explaining = 0.0
	del(src)

/obj/kumakuro/proc/say(message, S='sound/jbsounds/talk.ogg')
	if (!message)	return
	src.icon_state = "kumakuro_blink"

	var/heard = list()
	for(var/mob/M in view(20,src))
		if(M.client)	M.client.show_image(image('icons/mob/talk.dmi', src, "h2"), 30)
		M << "\icon[icon('icons/mob/JB_chaticon.dmi',"KURO")] <FONT COLOR=#4038A1><B>Kumakuro</B></FONT> says, \"[message]\""
		M << sound(S, volume=50)
		heard += M
	new/obj/maptexttest(message, src, 3, can_hear=heard)

/obj/kumakuro/proc/spin_animation(N)
	for(var/i = 0, i<N*4, i++)
		spawn(i+1)	if(src)	src.dir = turn(src.dir, -90)

/obj/item/clothing/neck/collar
	name = "protective collar"
	icon = 'icons/obj/JB_clothes.dmi'
	icon_state = "collar"
	item_state = "collar"
	desc = "Breaking it is harder than getting broken by it."
	removable = 0
	var/counter = 0.0
	var/beeping = 0.0

/mob/living/carbon/human/proc/collar_beep()
	if(istype(src.neck,/obj/item/clothing/neck/collar))
		var/obj/item/clothing/neck/collar/C = src.neck
		if(!C.beeping)
			C.beeping = 1.0
			src.visible_message("[SRED]<I>[chaticon(src)]'s collar begins to beep uncontrollably.</I>[_S]")

			for(var/i=0, i<10, i++)
				spawn(i*10)
					if(src && C)
						playsound(src.loc, 'sound/jbsounds/kumakuro_beep.ogg', 50)
						if(i == 9)	src.collar_explode()

/mob/living/carbon/human/proc/collar_4am()
	if(istype(src.neck,/obj/item/clothing/neck/collar))
		var/obj/item/clothing/neck/collar/C = src.neck
		for(var/i=0, i<10, i++)
			spawn(i*300)
				if(src && C)
					if(C.counter == 1 || src.stat == 2 || (clock && clock.hours == 5))	break
					if(!(mind && mind.special_role == "Mastermind")) src << "<I>Your collar beeps. <B>[SRED]Time is ticking.[_S]</B></I>"
					playsound(src.loc, 'sound/jbsounds/kumakuro_beep.ogg', 50)

/mob/living/carbon/human/proc/collar_explode()
	if(istype(src.neck,/obj/item/clothing/neck/collar) && src.organs["head"])
		var/datum/organ/external/E = src.organs["head"]
		E.take_damage(300, 0, "CUT")
		E.take_damage(300, 0, "CUT")
		src.UpdateDamageIcon()
		src.updatehealth()

/obj/item/clothing/head/kumakuro
	name = "kumakuro disguise"
	icon_state = "kumakuro"

	attack_hand()
		return

	dropped(mob/user as mob)
		del(src)
		return

mob/proc/disguised_as_kumakuro()
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.mind && H.mind.special_role == "Mastermind" && istype(H.head,/obj/item/clothing/head/kumakuro))	return 1
	return 0


mob/proc/mastermind_speech(t as text)
	set category = "Mastermind"
	set name = "Kumakuro Says"
	if(KK)	KK.say(t)

mob/proc/mastermind_disguise()
	set category = "Mastermind"
	set name = "Kumakuro Mask"

	if(usr.stat || usr.paralysis || usr.stunned)	return

	if(KK)
		usr << "[SMAG]Not while Master is here.[_S]"
		return

	if(clock && (clock.hours == 18 || clock.hours == 5 || clock.hours == 6))
		usr << "[SMAG]Now is not the time.[_S]"
		return

	for(var/mob/living/carbon/human/H in oview(usr))
		if(H.stat > 0 || H.sleeping || H.paralysis || H.blinded)	continue
		usr << "[SMAG]I'm not stupid enough to try this with people around.[_S]"
		return

	if(ishuman(usr))
		var/mob/living/carbon/human/H = usr
		if(H.head)
			if(istype(H.head,/obj/item/clothing/head/kumakuro))
				H.drop_from_slot(H.head)
				H << "[SBLU]You remove your disguise.[_S]"
				H << sound('sound/jbsounds/parasite_down.ogg',volume=60)
				if(H.flash)	flick("deny",H.flash)
				return
			H << "[SMAG]I need to take off my <B>[H.head.name]</B> first.[_S]"
			return
		H.equip_if_possible(new/obj/item/clothing/head/kumakuro(src), slot_head)
		H.stand_icon = null
		H.lying_icon = null
		H << "[SBLU]You take on <B>Kumakuro</B>'s appearance.[_S]"
		H << sound('sound/jbsounds/parasite_down.ogg',volume=60)
		if(H.flash)	flick("deny",H.flash)

mob/proc/mastermind_cameras()
	set category = "Mastermind"
	set name = "Hidden Eyes"

	if(usr.stat || usr.paralysis || usr.weakened || usr.stunned)	return

	var/list/L = list("Cellar"=1, "1st Floor"=2, "2nd Floor"=3, "Rooftop"=4)
	var/pick = input(usr, "Pick an area.", "Hidden Eyes") as null|anything in L

	if(!pick)	return

	for(var/obj/cctv/S in world)
		var/old_showing_z = S.showing_z
		S.showing_z = L[pick]
		S.drawmap(usr)
		S.showing_z = old_showing_z

		usr << sound('sound/jbsounds/buttonclick.ogg',volume=80)
		usr.verbs -= /mob/proc/mastermind_cameras
		spawn(100)	usr.verbs += /mob/proc/mastermind_cameras
		return
	usr << "[SMAG]I can't seem to focus right now...[_S]"

mob/proc/mastermind_eyes()
	set category = "Mastermind"
	set name = "Kumakuro Vision"

	if(usr.stat || usr.paralysis || usr.weakened || usr.stunned || !usr.client)	return

	var/list/L = list()
	for(var/mob/living/carbon/human/H in world)	if(H != src)	L.Add(H)

	if(usr.client.eye != usr.client.mob && usr.pain)
		flick("static2", usr.pain)
		spawn(7)	if(usr.pain)	flick("blackfadeout", usr.pain)
		usr << 'sound/jbsounds/static.ogg'

	usr.client.eye = usr.client.mob

	if(!L.len)	return
	var/mob/pick = input(usr, "Pick a student.", "Kumakuro Vision") as null|anything in L

	if(pick && usr.client && usr.pain)
		if(usr.pain)				flick("static2", usr.pain)
		spawn(7)	if(usr.pain)	flick("blackfadeout", usr.pain)
		usr << 'sound/jbsounds/static.ogg'
		usr.client.eye = pick
		usr << "[SBLU][SRED]<B>Now Observing:[_S] <I>[chaticon(pick)]</I>.</B> <B>[SRED]Location:[_S] <I>[pick.loc.loc.name]</I>.</B>[_S]"
		return

mob/proc/mastermind_teleport()
	set category = "Mastermind"
	set name = "Kumakuro Jump"

	if(usr.stat || usr.paralysis || usr.stunned)	return

	if(!usr.disguised_as_kumakuro())
		usr << "[SMAG]I must take on <B>Master</B>'s form first.[_S]"
		return
	if(KK)
		usr << "[SMAG]Not while Master is here.[_S]"
		return

	if(clock && clock.hours == 18)
		usr << "[SMAG]Now is not the time.[_S]"
		return

	var/list/AL = list()
	for(var/area/A in world)
		if(A.name in list("Space","Outside","start area","Cellar","1F","2F","?"))	continue
		AL |= (A)

	var/area/pickA = input(usr, "Pick a room.", "Teleport") as null|anything in AL

	if(isarea(pickA))
		var/list/AT = get_area_turfs(pickA)
		var/turf/DEST = null
		for(var/turf/T in AT)	if(T.density || (locate(/obj) in T) || (locate(/mob) in T))	AT.Remove(T)
		if(AT.len)	DEST = pick(AT)

		if(isturf(DEST))
			usr.verbs -= /mob/proc/mastermind_teleport

			var/atom/movable/overlay/animation = new /atom/movable/overlay(DEST)
			animation.icon = 'icons/obj/JB_objs.dmi'
			animation.layer = 4.5

			flick(icon('icons/obj/JB_objs.dmi',"kumakuro_dismiss"),usr)
			flick("kumakuro_summon", animation)

			playsound(usr.loc, 'sound/jbsounds/kuromarudismiss.ogg', 55)
			playsound(DEST, 'sound/jbsounds/kuromarusummon.ogg', 55)

			spawn(10)
				usr.verbs += /mob/proc/mastermind_teleport
				usr.dir = SOUTH
				usr.loc = DEST
				del(animation)

mob/proc/mastermind_announcement()
	set category = "Mastermind"
	set name = "School Announcement"

	if(usr.stat || usr.paralysis || usr.stunned)	return

	if(KK)
		usr << "[SMAG]Not while Master is here.[_S]"
		return

	if(clock && clock.hours == 18)
		usr << "[SMAG]Now is not the time.[_S]"
		return

	var/A = input(usr, "What do you want to announce?", "School Announcement", null) as message
	A = copytext(A,1,800)

	if(A)
		if(length(A) < 10)
			usr << "[SMAG]I think I can make a better announcement than that.[_S]"
			return

		for(var/mob/M in world)
			if(istype(M,/mob/new_player) || !M.client)	continue
			M << sound('sound/jbsounds/announcement.ogg', volume=75)
			M << "<HR><CENTER><B><U><FONT SIZE=4 COLOR=RED>School Announcement</FONT></U></B><BR><I>[A]</I></CENTER><HR>"

		usr.verbs -= /mob/proc/mastermind_announcement
		spawn(3000)	usr.verbs += /mob/proc/mastermind_announcement

mob/proc/mastermind_lock()
	set category = "Mastermind"
	set name = "Lock Shift"

	if(usr.stat || usr.paralysis || usr.stunned || usr.lying)	return

	if(KK)
		usr << "[SMAG]Not while Master is here.[_S]"
		return

	if(clock && clock.hours == 18)
		usr << "[SMAG]Now is not the time.[_S]"
		return

	var/turf/T = get_step(usr, usr.dir)
	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in T
	var/obj/incinerator/I = locate(/obj/incinerator) in T

	if(D && D.locked)
		D.locked = 0.0
		D.password = ""
	else if(I && I.locked)
		I.locked = 0.0
	else
		usr << "[SMAG]There's nothing locked there.[_S]"
		return

	playsound(T, 'sound/jbsounds/lockpick.ogg', 50, 0)
	usr.verbs -= /mob/proc/mastermind_lock
	spawn(6000)	usr.verbs += /mob/proc/mastermind_lock

mob/proc/mastermind_help()
	set category = "Mastermind"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Mastermind</DIV>Your plan went exactly as planned.<BR>With the help you got, how could it not?<BR>\
Being perfectly exempt from the rules of your game, you are free to sit back and enjoy the show you've crafted, or, you may \
choose to get the Revenge you've so sought for.<BR>Regardless, you'll be having your fun tonight.<BR>\
The helpful Yokai <B>Kumakuro</B> has gifted you certain abilities to turn the students' Distrust into your entertainment:<BR><BR>\
<DIV>School Announcement</DIV>Broadcast an announcement using speakers you've set up in the school.<BR>5 minute cooldown.<BR><BR>\
<DIV>Lock Shift</DIV>Unlock anything in front of you. Works on the Incinerator.<BR>10 minute cooldown.<BR><BR>\
<DIV>Hidden Eyes</DIV>Observe the school's activity through your many hidden cameras.<BR><BR>\
<DIV>Kumakuro Vision</DIV>Use Master's eye to locate students throughout the school.<BR>Use again to cancel.<BR><BR>\
<DIV>Kumakuro Mask</DIV>Take on Master's appearance.<BR>Usable only while the game is in session.<BR><BR>\
<DIV>Kumakuro Jump</DIV>Shift between rooms.<BR>Usable only when disguised.<BR><BR>\
<DIV>Kumakuro Says</DIV>Suggest useful things for Master to say.<BR>Usable only when the real Kumakuro is present.<BR><BR>"
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=mastermindhelp;size=500x500")
	return
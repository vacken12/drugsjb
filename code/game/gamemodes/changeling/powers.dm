/*
conversion: absorb
Last resort (gibs the parasites current host body but they become the tiny bug
		parasite itself and can find and worm their way into any corpse or living being maybe?)
*/
/mob/proc/parasite_voice(mob/target as mob in oview())
	set name = "Mimic Voice (1)"
	set category = "Parasite"

	if(iscarbon(target) && ishuman(usr))
		var/mob/living/carbon/C = target
		var/mob/living/carbon/human/P = usr

		var/message = trim(say_emphasis(copytext(sanitize(input(P,"What will we say?","Mimic Voice",null) as null|text),1,MAX_MESSAGE_LEN)))
		if (!message)	return
		message = trim(message)
		if (!message)	return
		var/message_range = 7
		var/italics = 0

		if (copytext(message, 1, 2) == "*")
			P.parasite_msg("That would be impossible.")
			return

		if(!P.try_parasite_power(1))	return

		if (copytext(message, 1, 2) == "#")
			message = copytext(message, 2)
			message_range = 1
			italics = 1

		var/list/listening = hearers(message_range, get_turf(C))
		if(istype(C.loc,/obj/closet))	for(var/mob/M in C.loc)	listening += M
		listening -= C	//the target can't hear

		var/message_backup = message

		var/rendered = null
		if (listening.len)
			var/message_a = !italics ? src.say_quote(message) : "whispers, \"<I>[message]</I>\""
			rendered = "[chaticon(C)] [message_a]"

			for (var/mob/M in listening)
				M.show_message(rendered, 2)
				if(!italics)
					if(M.client)	M.client.show_image(image('icons/mob/talk.dmi', C, "h[say_test(message)]"), 30)
					M << sound('sound/jbsounds/talk.ogg', volume=20)

		for (var/mob/M in world)
			if (istype(M, /mob/new_player))	continue
			if (isghost(M))
				var/mob/dead/observer/O = M
				if (!O.global_ghost_ears)	continue
			if (M.stat > 1 && !(M in listening))
				M.show_message(rendered, 2)
				listening += M

		new/obj/maptexttest(message_backup, C, italics?2:0, can_hear=listening)

/mob/proc/parasite_sting_explosion(mob/target as mob in oview(1))
	set name = "Explosive Sting (20)"
	set category = "Parasite"

	if(ishuman(target) && ishuman(usr))
		var/mob/living/carbon/human/T = target
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis || (locate(/obj/item/weapon/grab) in P.grabbed_by)) return
		if(T.mind && T.mind.special_role)
			P.parasite_msg("Their body is immune to this strain.")
			return
		if(!do_mob(P, T, 50))	return
		if(!P.try_parasite_power(20))	return

		P << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)
		T << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)

		P << "<CENTER>... <I>We stealthily sting [chaticon(T)].</I> ...</CENTER>"
		T << "[SRED]<I>You feel a small prick.</I>[_S]"
		T.stunned += rand(2,4)
		P.sting_victim = T

		P.verbs -= /mob/proc/parasite_sting_explosion
		P.verbs += /mob/proc/parasite_detonate
		P << "[SBLU]<B>Use <I>Detonate</I> in the <I>Commands</I> tab to detonate the explosive strain.</B>[_S]"

/mob/proc/parasite_detonate()
	set category = "Parasite"
	set name = "= Detonate"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr
		if(!P.sting_victim || !ishuman(P.sting_victim))	return
		var/mob/living/carbon/human/V = P.sting_victim

		P.verbs -= /mob/proc/parasite_detonate

		V.visible_message("[SGRN]<B><I>An alarming rumble can be heard coming from within somebody...!</B></I>[_S]")
		shake_animation(V)
		playsound(V.loc, 'sound/jbsounds/parasite_blade1.ogg', 35)
		sleep(15)
		playsound(V.loc, 'sound/jbsounds/parasite_spithit.ogg', 35)
		playsound(V.loc, 'sound/jbsounds/boom1.ogg', 85, 1, gs=1)

		V.oxyloss += rand(50,70)
		V.toxloss += rand(50,70)
		V.updatehealth()

		for(var/A in list("l_arm","r_arm","l_leg","r_leg"))
			if(prob(20))	continue
			if(istype(V.organs[A],/datum/organ/external))
				var/datum/organ/external/E = V.organs[A]
				E.droplimb(A)

		for(var/turf/T in range(3,V))
			var/dist = get_dist(V.loc,T)
			var/image/I = image('icons/mob/screen1.dmi',"acid",layer=5)
			spawn(dist)
				T.overlays+=I
				spawn(dist+10)	T.overlays-=I

		for(var/mob/living/carbon/human/M in range(3,V.loc))
			var/d = get_dist(V.loc,M.loc)
			if(d < 1) d = 1
			M.paralysis += 30
			M.oxyloss += 30/d
			var/organ = M.organs[ran_zone("head")]
			if (organ && istype(organ, /datum/organ/external))
				var/datum/organ/external/temp = organ
				temp.take_damage(75/d)
			M.UpdateDamageIcon()
			M.updatehealth()

/mob/proc/parasite_sting_eyes(mob/target as mob in oview(1))
	set category = "Parasite"
	set name = "Blinding Sting (14)"

	if(ishuman(target) && ishuman(usr))
		var/mob/living/carbon/human/T = target
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis || (locate(/obj/item/weapon/grab) in P.grabbed_by)) return
		if(!do_mob(P, T, 25))	return
		if(!P.try_parasite_power(14))	return

		P << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)
		T << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)

		P << "<CENTER>... <I>We stealthily sting [chaticon(T)].</I> ...</CENTER>"
		T << "[SRED]<I>You feel a small prick.</I>[_S]"
		T.eye_blurry += 25
		spawn(10)	T.eye_blind += 16

		P.verbs -= /mob/proc/parasite_sting_eyes
		spawn(600)	P.verbs += /mob/proc/parasite_sting_eyes

/mob/proc/parasite_sting_stun(mob/target as mob in oview(1))
	set category = "Parasite"
	set name = "Paralyzing Sting (16)"

	if(ishuman(target) && ishuman(usr))
		var/mob/living/carbon/human/T = target
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis || (locate(/obj/item/weapon/grab) in P.grabbed_by)) return
		if(!do_mob(P, T, 25))	return
		if(!P.try_parasite_power(16))	return

		P << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)
		T << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)

		P << "<CENTER>... <I>We stealthily sting [chaticon(T)].</I> ...</CENTER>"
		T << "[SRED]<I>You feel a small prick.</I>[_S]"
		T.stunned += rand(8,14)

		P.verbs -= /mob/proc/parasite_sting_stun
		spawn(600)	P.verbs += /mob/proc/parasite_sting_stun

/mob/proc/parasite_sting_mute(mob/target as mob in oview(1))
	set category = "Parasite"
	set name = "Silencing Sting (14)"

	if(ishuman(target) && ishuman(usr))
		var/mob/living/carbon/human/T = target
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis || (locate(/obj/item/weapon/grab) in P.grabbed_by)) return
		if(!do_mob(P, T, 25))	return
		if(!P.try_parasite_power(14))	return

		P << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)
		T << sound('sound/jbsounds/vampire_fangs.ogg',volume=20)

		P << "<CENTER>... <I>We stealthily sting [chaticon(T)].</I> ...</CENTER>"
		T << "[SRED]<I>You feel a small prick.</I>[_S]"
		T.sdisabilities |= 2
		spawn(rand(200,400))	T.sdisabilities &= ~2

		P.verbs -= /mob/proc/parasite_sting_mute
		spawn(600)	P.verbs += /mob/proc/parasite_sting_mute

/mob/proc/parasite_paroxysm()
	set category = "Parasite"
	set name = "Paroxysm (12)"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis)	return
		if(!P.try_parasite_power(12))	return

		if(P.flash)	flick("heal", P.flash)
		var/BST = rand(4,8)
		var/ends_in = rand(300,600)

		for(var/A in stats)	P.stat_alt(A, BST, ends_in)
		P << sound('sound/jbsounds/parasite_up.ogg',volume=60)

		spawn(ends_in)
			if(P.flash)	flick("heal", P.flash)
			P << sound('sound/jbsounds/parasite_down.ogg',volume=60)

		P.verbs -= /mob/proc/parasite_paroxysm
		spawn(1800)	P.verbs += /mob/proc/parasite_paroxysm

/mob/proc/parasite_thermal()
	set category = "Parasite"
	set name = "Hunting Mode (10)"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.mutations & 32 || P.paralysis)	return
		if(!P.try_parasite_power(10))	return

		if(P.flash)	flick("thermal_anim", P.flash)
		P << sound('sound/jbsounds/parasite_thermal.ogg', volume=65)
		P.mutations |= 32
		spawn(600)	P.mutations &= ~32

		P.verbs -= /mob/proc/parasite_thermal
		spawn(1200)	P.verbs += /mob/proc/parasite_thermal

/mob/proc/parasite_neurotoxin(mob/target as mob in oview())
	set category = "Parasite"
	set name = "Spit Acid (8)"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis || P.lying || (locate(/obj/item/weapon/grab) in P.grabbed_by))	return
		if(!P.try_parasite_power(8))	return

		P.visible_message("[SGRN][chaticon(P)] expells a sickly substance from [his(P)] maw![_S]")

		create_beam(P, target, /obj/beam/a_laser/neurotoxin)
		playsound(P.loc, 'sound/jbsounds/parasite_spit.ogg', 60)

		P.verbs -= /mob/proc/parasite_neurotoxin
		spawn(120)	P.verbs += /mob/proc/parasite_neurotoxin

/mob/proc/parasite_arm_blade()
	set category = "Parasite"
	set name = "Arm Blade (18)"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if (P.p_blade || P.stat || P.paralysis)	return
		if (!P.try_parasite_power(18))	return

		playsound(P.loc, 'sound/jbsounds/parasite_blade1.ogg', 35)
		sleep(15)
		playsound(P.loc, 'sound/jbsounds/parasite_blade2.ogg', 65)

		var/arm_type = !P.hand ? "r_arm" : "l_arm"
		if(istype(P.organs[arm_type],/datum/organ/external))
			var/datum/organ/external/E = P.organs[arm_type]
			E.droplimb(arm_type)

		var/obj/item/weapon/armblade/A = new/obj/item/weapon/armblade(P)
		A.hand = P.hand
		P.p_blade = A
		P.visible_message("[SRED]<I>[chaticon(P)]'s arm explodes into a fleshy, deformed blade!</I>[_S]")
		if(P.flash)	flick("pain", P.flash)

		P.verbs -= /mob/proc/parasite_arm_blade
		spawn(3600)	P.verbs += /mob/proc/parasite_arm_blade

var/last_hivemind_msg = ""
/mob/proc/parasite_hivemind(message as text)
	set category = "Parasite"
	set name = "= Hivemind"

	if((ishuman(usr) || isghost(usr)) && !isnull(message))
		var/list/L = list("Parasite", "Absorbed")
		if(prob(10))	L += "Parasite Hunter"
		last_hivemind_msg = message
		usr.whisper(message)
		for(var/mob/M in world)	if(M.mind && (M.mind.special_role in L))	M.parasite_msg("[SRED][message][_S]")

/mob/proc/parasite_lock()
	set category = "Parasite"
	set name = "Melt Lock (6)"

	if(ishuman(usr) && usr.stat != 2)
		var/mob/living/carbon/human/P = usr
		var/turf/T = get_step(P, P.dir)
		var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in T
		var/obj/incinerator/I = locate(/obj/incinerator) in T

		if(D && D.locked)
			if (!P.try_parasite_power(6))	return
			D.locked = 0.0
			D.password = ""
		else if(I && I.locked)
			if (!P.try_parasite_power(6))	return
			I.locked = 0.0
		else
			P.parasite_msg("Nothing is locked in front of us.")
			return

		for(var/mob/M in view(src))	if(M.flash)	flick("acid",M.flash)
		playsound(T, 'sound/jbsounds/parasite_spithit.ogg', 80)
		P.visible_message("[SGRN][chaticon(P)] expells a sickly substance from [his(P)] maw![_S]")

		P.verbs -= /mob/proc/parasite_lock
		spawn(600)	P.verbs += /mob/proc/parasite_lock

/mob/proc/parasite_energy()
	set category = "Parasite"
	set name = "Adrenaline Burst (4)"

	if(ishuman(usr) && usr.stat != 2)
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis)	return
		if(!P.try_parasite_power(4))	return

		if(P.flash)	flick("heal", P.flash)
		P.update_energy(5000)
		P.parasite_msg("We are fully reenergized.")
		P << sound('sound/jbsounds/parasite_power.ogg',volume=60)

		P.verbs -= /mob/proc/parasite_energy
		spawn(3000)	P.verbs += /mob/proc/parasite_energy

/mob/proc/parasite_lung()
	set category = "Parasite"
	set name = "Lung Surge (2)"

	if(ishuman(usr) && usr.stat != 2)
		var/mob/living/carbon/human/P = usr

		if(!P.try_parasite_power(2))	return

		if(P.flash)	flick("burn", P.flash)
		P.oxyloss = 0
		P.parasite_msg("We fully contract the vessel's lungs.")
		P << sound('sound/jbsounds/parasite_power.ogg',volume=60)

		P.verbs -= /mob/proc/parasite_lung
		spawn(3000)	P.verbs += /mob/proc/parasite_lung

/mob/proc/parasite_fakedeath()
	set category = "Parasite"
	set name = "- Regenerative Stasis"

	if(ishuman(usr) && !(usr.mutations & 64))
		var/mob/living/carbon/human/P = usr

		if(P.parasite_death)
			P.parasite_msg("We are already regenerating.")
			return

		var/list/limbs_list = list("head","r_arm","r_hand","l_arm","l_hand","r_leg","r_foot","l_leg","l_foot")

		if(locate(/mob/proc/ghostize) in P.verbs) P.verbs -= /mob/proc/ghostize
		P.parasite_msg("We will regenerate our form.")
		P.paralysis = 20
		P.parasite_death = 1
		P.emote("deathgasp")

		for(var/t in P.organs_bleeding)
			if (istype(P.organs_bleeding[t], /datum/organ/external))
				var/datum/organ/external/E = P.organs_bleeding[t]
				E.bleeding = 0
				P.organs_bleeding.Remove(t)

		for(var/T in limbs_list)
			if(!(T in P.organs))
				P.parasite_msg("We will restore the <FONT COLOR=RED>[parse_zone(T)]</FONT>.")
				sleep(120)
				var/l_type = text2path("/datum/organ/external/[T]")
				if(ispath(l_type))
					if(P.p_blade && ((T == "r_arm" && P.p_blade.hand == 0) || (T == "l_arm" && P.p_blade.hand == 1)))	del(P.p_blade)
					var/datum/organ/external/E = new l_type(P)
					E.owner = P
					P.organs[T] = E
					P.update_clothing()
					P.update_body()

		for(var/t in P.organs)
			if (istype(P.organs[t], /datum/organ/external))
				var/datum/organ/external/E = P.organs[t]
				if(!E.brute_dam && !E.burn_dam) continue
				sleep(80)
				E.heal_damage(500,500)
				E.bleeding = 0

		sleep(80)
		if(P.flash)	flick("heal",P.flash)
		P << sound('sound/jbsounds/vampire_powerup.ogg', volume=25, channel=C_POWERS)
		P.parasite_death = 0
		P.oxyloss = 0
		P.toxloss = 0
		P.stat = 0
		P.health = 100
		P.updatehealth()
		P.UpdateDamageIcon()
		P.paralysis = 0
		P.weakened = 0
		P.stunned = 0
		P.reagents.clear_reagents()
		P.visible_message("[SRED][chaticon(P)] appears to come back to life.[_S]",\
		"<CENTER>... <I>We have regenerated this vessel.</I> ...</CENTER>")

		P.verbs -= /mob/proc/parasite_fakedeath
		spawn(2400)	P.verbs += /mob/proc/parasite_fakedeath
	return

/mob/proc/parasite_absorb()
	set category = "Parasite"
	set name = "- Absorb"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if (P.stat)	return

		if (!isgrab(P.equipped()))
			P.parasite_msg("We must first grab an organism.")
			return

		var/obj/item/weapon/grab/G = P.equipped()
		var/mob/M = G.affecting

		if (!ishuman(M) || M.mutations & 64)
			P.parasite_msg("We do not need this organism.")
			return

		if (!G.killing)
			P.parasite_msg("We must assume a tighter grip.")
			return

		var/mob/living/carbon/human/T = M

		if (!T.absorbed_dna.len || !T.dna)
			P.parasite_msg("We do not need this organism.")
			return

		P << "<CENTER>... <I>We must now hold still.</I> ...</CENTER>"
		if (!do_mob(P, T, 180))	return
		P.visible_message("[SRED][chaticon(P)] extends a fleshy proboscis![_S]",\
		"<CENTER>... <I>We extend our proboscis.</I> ...</CENTER>")
		if (!do_mob(P, T, 180))	return

		if(T.mind && T.mind.special_role == "Parasite Hunter")
			if(T.hunter_regain_consciousness())
				playsound(P.loc, 'sound/jbsounds/parasite_scream.ogg', 90)
				P.visible_message("[SRED][chaticon(T)] suddenly springs back up violently![_S]",\
				"<CENTER>... <I>The structure interfered with our genomes ... We must terminate it immediately</I> ...</CENTER>")
				P.visible_message("[SRED][chaticon(P)] lets out a guttural yell![_S]")
				P.Weaken(rand(6,12))
				P.eye_blurry += rand(6,12)
				T.hunter_get_powers()
				if(P.flash)	flick("e_flash", P.flash)
				if(T.flash)	flick("roundstart", T.flash)
			else
				P.parasite_msg("This rebellious vessel poses a threat to the unconsciousness.")
				P.parasite_msg("His structure is far too dangerous to take.")
			del(G)
			return

		P.visible_message("[SRED][chaticon(P)] stabs [chaticon(T)] with the proboscis![_S]",\
		"<CENTER>... <I>We stab [T] with the proboscis.</I> ...</CENTER>")
		T.oxyloss += 40
		if (!do_mob(P, T, 180))	return
		P.visible_message("[SRED][chaticon(P)] sucks the fluids from [chaticon(T)]![_S]",\
		"<CENTER>... <I>We have seized [T]'s biology.</I> ...</CENTER>")

		P.culprit_points += 20
		P << sound('sound/jbsounds/roundstart_parasite.ogg', volume=65)
		P.absorbed_dna += T.absorbed_dna
		if(T.mind)		P.absorbed_minds[T.real_name] = T.mind
		P.parasite_msg("[chaticon(T)] has been assimilated into The Unconsciousness.")
		T.death(0)
		T.mutations |= 64
		T.update_body()
		if(T.uwear && findtext(T.uwear.name, T.real_name))	T.uwear.name = initial(T.uwear.name)

		T.verbs += /mob/proc/parasite_hivemind
		if(T.mind)	T.mind.special_role = "Absorbed"

		if(T.ghost)
			T.ghost.verbs += /mob/proc/parasite_hivemind
			if(!T.ghost.mind)
				T.ghost.mind = new
				T.ghost.mind.current = T.ghost
			if(T.ghost.mind)	T.ghost.mind.special_role = "Absorbed"

		var/mob/N = (T.ghost) ? T.ghost : T
		N << sound('sound/jbsounds/roundstart_parasite.ogg', volume=65)
		N.parasite_msg("You have been assimilated into The Unconsciousness.")
		N.parasite_msg("You may now converse with the rest of the hivemind.")

/mob/proc/parasite_shapeshift()
	set category = "Parasite"
	set name = "- Transform"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat)	return

		if (P.absorbed_dna.len <= 1)
			P.parasite_msg("We have not yet absorbed any compatible DNA.")
			return

		var/obj/dna_holder/S = input("Select the target DNA: ", "Target DNA", null) in P.absorbed_dna

		if (S && istype(S,/obj/dna_holder))
			P.visible_message("[SRED]<I><B>[P]</B> transforms into <B>[S.name]</B>!</I>[_S]")
			for(var/mob/living/carbon/human/H in view())	if(H.flash)	flick("pain",H.flash)

			P.real_name		= S.name
			P.gender		= S.gender
			if(S.b_size)	P.b_size = S.b_size
			if(S.d_size)	P.d_size = S.d_size

			P.h_style		= S.h_style
			P.s_tone		= S.s_tone

			P.h_color		= S.h_col
			P.e_color		= S.e_col

			P.homeroom		= S.hroom
			P.description	= S.desc

			P.update_body()
			P.update_clothing()



////////////////////////////////////////////////////////////////
///////////////////HUNTER POWERS////////////////////////////////
///////////////////HUNTER POWERS////////////////////////////////
////////////////////////////////////////////////////////////////
/mob/proc/hunter_arm_blade()
	set category = "Parasite Hunter"
	set name = "Arm Blade"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if (P.p_blade || P.stat || P.paralysis || (locate(/obj/item/weapon/armblade) in P))	return

		playsound(P.loc, 'sound/jbsounds/parasite_blade1.ogg', 35)
		sleep(15)
		playsound(P.loc, 'sound/jbsounds/parasite_blade2.ogg', 65)
		P.visible_message("[SRED]<I>[chaticon(P)]'s arm contorts into a sinewy blade!</I>[_S]")
		P.drop_item()
		var/obj/item/weapon/armblade/A = new/obj/item/weapon/armblade(P)
		if(P.hand)		P.l_hand = A
		else			P.r_hand = A
		P.update_clothing()
		A.force = 10.0

		P.verbs -= /mob/proc/hunter_arm_blade
		spawn(300)	P.verbs += /mob/proc/hunter_arm_blade

/mob/proc/hunter_thermal()
	set category = "Parasite Hunter"
	set name = "Hunting Mode"

	if(ishuman(usr) && world.time > usr.last_special)
		var/mob/living/carbon/human/P = usr

		if(P.stat == 2 || P.paralysis)	return

		P.last_special = world.time + 30
		P << sound('sound/jbsounds/parasite_thermal.ogg', volume=65)
		if (P.mutations & 32)
			P.mutations &= ~32
			if(P.flash)	flick("heal", P.flash)
		else
			P.mutations |= 32
			if(P.flash)	flick("thermal_anim", P.flash)

		P.update_body()

/mob/proc/hunter_fakedeath()
	set category = "Parasite Hunter"
	set name = "Regenerative Stasis"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr
		var/list/limbs_list = list("head","r_arm","r_hand","l_arm","l_hand","r_leg","r_foot","l_leg","l_foot")
		P << "[SMAG]I will now focus on restoring my strength...[_S]"
		P.paralysis = 20
		P.emote("deathgasp")

		for(var/t in P.organs_bleeding)
			if (istype(P.organs_bleeding[t], /datum/organ/external))
				var/datum/organ/external/E = P.organs_bleeding[t]
				E.bleeding = 0
				P.organs_bleeding.Remove(t)

		for(var/T in limbs_list)
			P.paralysis = 20
			if(!(T in P.organs))
				sleep(80)
				if(P.paralysis)
					var/l_type = text2path("/datum/organ/external/[T]")
					if(ispath(l_type))
						var/datum/organ/external/E = new l_type(P)
						E.owner = P
						P.organs[T] = E
						P.update_clothing()
						P.update_body()

		for(var/t in P.organs)
			P.paralysis = 20
			if (istype(P.organs[t], /datum/organ/external))
				if(P.paralysis)
					var/datum/organ/external/E = P.organs[t]
					sleep(40)
					E.heal_damage(20,20)

		if(P.paralysis)
			P.oxyloss = 0
			P.toxloss = 0
			P.stat = 0
			P.updatehealth()
			P.UpdateDamageIcon()
			P.paralysis = 0
			P.weakened = 0
			P.stunned = 0
			P.reagents.clear_reagents()
			P.visible_message("[SRED][chaticon(P)] appears to come back to life.[_S]")

			P.verbs -= /mob/proc/hunter_fakedeath
			spawn(1200)	P.verbs += /mob/proc/hunter_fakedeath

/mob/proc/hunter_paroxysm()
	set category = "Parasite Hunter"
	set name = "Paroxysm"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis)	return

		P << "[SMAG]I feel a surge in power.[_S]"
		if(P.flash)	flick("heal", P.flash)
		P << sound('sound/jbsounds/parasite_up.ogg',volume=60)
		for(var/A in stats)	P.stat_alt(A, rand(4,8), 600)

		spawn(600)
			P << "[SMAG]I feel more relaxed.[_S]"
			if(P.flash)	flick("heal", P.flash)
			P << sound('sound/jbsounds/parasite_down.ogg',volume=60)

		P.verbs -= /mob/proc/hunter_paroxysm
		spawn(3600)	P.verbs += /mob/proc/hunter_paroxysm

/mob/proc/hunter_energy()
	set category = "Parasite Hunter"
	set name = "Adrenaline Burst"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis)	return

		if(P.flash)	flick("heal", P.flash)
		P.update_energy(5000)
		P << "[SMAG]I feel reenergized.[_S]"
		P << sound('sound/jbsounds/parasite_power.ogg',volume=60)

		P.verbs -= /mob/proc/hunter_energy
		spawn(3000)	P.verbs += /mob/proc/hunter_energy

/mob/proc/hunter_lung()
	set category = "Parasite Hunter"
	set name = "Lung Surge"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat == 2)	return

		if(P.flash)	flick("burn", P.flash)
		P.oxyloss = 0
		P << "[SMAG]I feel lighter.[_S]"
		P << sound('sound/jbsounds/parasite_power.ogg',volume=60)

		P.verbs -= /mob/proc/hunter_lung
		spawn(3000)	P.verbs += /mob/proc/hunter_lung

/mob/proc/hunter_absorb()
	set category = "Parasite Hunter"
	set name = "Absorb"

	if(ishuman(usr))
		var/mob/living/carbon/human/P = usr

		if(P.stat)	return

		if (!isgrab(P.equipped()))
			P << "[SMAG]I need to get a hold of somebody first.[_S]"
			return

		var/obj/item/weapon/grab/G = P.equipped()
		var/mob/M = G.affecting

		if (!ishuman(M) || !M.mind || (M.mind && M.mind.special_role != "Parasite"))
			P << "[SMAG]This is simply not who I'm looking for.[_S]"
			return

		if (!G.killing)
			P << "[SMAG]I should handle this beast a little rougher.[_S]"
			return

		var/mob/living/carbon/human/T = M
		playsound(P.loc, 'sound/jbsounds/parasite_blade1.ogg', 75)
		P.visible_message("[chaticon(P)] extends a crooked proboscis from [his(P)] spine!","[SMAG]I ready my sanctifier...[_S]")
		if(!do_mob(P, T, 50))	return

		for(var/t in T.organs)
			if (t == "chest" || t == "groin")	continue
			if (istype(T.organs[t], /datum/organ/external))
				var/datum/organ/external/E = T.organs[t]
				var/A = parse_zone(E.name)
				P.visible_message("[chaticon(P)] contorts the proboscis around [chaticon(T)]'s [A]!"\
				,"[SMAG]I envelop it around the beast's [A]...![_S]")
				if(!do_mob(P, T, 100))
					P << "[SMAG]<I>DAMN IT! I need to try again!</I>[_S]"
					return
				E.droplimb(E.name)
				T.Weaken(10)
				playsound(T.loc, 'sound/jbsounds/parasite_scream.ogg', 90)
				if(T.flash)	flick("pain", T.flash)

		playsound(P.loc, 'sound/jbsounds/vampire_fangs.ogg', 75)
		P.visible_message("[chaticon(P)] hovers the proboscis over [chaticon(T)]'s chest!",\
		"[SMAG]I prepare to pierce the beast's heart, ready for my final blow![_S]")
		if(!do_mob(P, T, 50))
			P << "[SMAG]<I>GRAH! I need to try again!</I>[_S]"
			return
		P.visible_message("<I>[chaticon(P)] slams the proboscis into [chaticon(T)]'s core!</I>",\
		"[SMAG]<B><I>I banish the creature, absorbing its lifeforce and stopping the Parasite within...!</I></B>[_S]")
		playsound(T.loc, 'sound/jbsounds/parasite_scream.ogg', 90)
		T.gib()
		P.hunter_get_powers()
		del(G)
		return

/mob/proc/hunter_intercept()
	set category = "Parasite Hunter"
	set name = "Intercept Hivemind"

	if(ishuman(usr) && last_hivemind_msg)
		var/mob/living/carbon/human/P = usr

		if(P.stat || P.paralysis)	return

		P.parasite_msg("<FONT COLOR=RED>[last_hivemind_msg]</FONT>")
		last_hivemind_msg = ""

		P.verbs -= /mob/proc/hunter_intercept
		spawn(300)	P.verbs += /mob/proc/hunter_intercept
	else	usr << "[SMAG]I don't hear anything.[_S]"

/mob/proc/parasite_help()
	set category = "Parasite"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Parasite</DIV>This body is nothing more than a temporary vessel used to assimilate into JB High.<BR>\
Tonight, however, the student body will be introduced to a different kind of Assimilation.<BR>\
You and the other Active Parasite are to absorb the biology of all Students to ensure the survival of the Unconsciousness.<BR>\
Your Plasma regenerates according to how many genetic structures you have seized. It can then be spent on your powerful abilities:<BR><BR>\
<DIV>Absorb</DIV>After strangling our victim, we will absorb their genetic structure.<BR><BR>\
<DIV>Transform</DIV>We will readapt our vessel's current biological makeup.<BR><BR>\
<DIV>Hivemind</DIV>We will transmit a message to other members of The Collective Unconsciousness.<BR><BR>\
<DIV>Regenerative Stasis</DIV>We shut down the body to restore it back to its original state.<BR>4 minute cooldown.<BR><BR>\
<DIV>Mimic Voice (1)</DIV>We speak for our victim, who won't hear our impression.<BR>No cooldown.<BR><BR>\
<DIV>Lung Surge (2)</DIV>We will reset the vessel's oxygen intake back to regular levels.<BR>5 minute cooldown.<BR><BR>\
<DIV>Adrenaline Burst (4)</DIV>We introduce adrenaline into the vessel to reenergize it.<BR>5 minute cooldown.<BR><BR>\
<DIV>Melt Lock (6)</DIV>We melt a lock in front of us with a corrosive acid.<BR>1 minute cooldown.<BR><BR>\
<DIV>Spit Acid (8)</DIV>We hurl a deadly neurotoxin at a victim.<BR>12 second cooldown.<BR><BR>\
<DIV>Hunting Mode (10)</DIV>The perception is heightened for a minute.<BR>1 minute cooldown.<BR><BR>\
<DIV>Paroxysm (12)</DIV>A short but powerful increase of the body's capacities.<BR>3 minute cooldown.<BR><BR>\
<DIV>Blinding Sting (14)</DIV>We inject the victim with chemicals that paralyze the optic nerve.<BR>1 minute cooldown.<BR><BR>\
<DIV>Silencing Sting (14)</DIV>The injection will freeze our victim's vocal cords shut.<BR>1 minute cooldown.<BR><BR>\
<DIV>Paralyzing Sting (16)</DIV>Our victim will be temporarily rendered immobile.<BR>1 minute cooldown.<BR><BR>\
<DIV>Arm Blade (18)</DIV>We extend a powerful blade in place of the vessel's arm.<BR>6 minute cooldown.<BR><BR>\
<DIV>Explosive Sting (20)</DIV>We implant the victim with a strain that can be <B>Detonated</B>.<BR>The explosion will release and spread \
a concussive neurotoxin.<BR>One time use."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=parasitehelp;size=500x500")

/mob/proc/hunter_help()
	set category = "Parasite Hunter"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Parasite Hunter</DIV>To them, you're just a lunatic. But tonight they'll need your help against the Unconsciousness.<BR>\
Your power may be limited now, but the enemy can unknowingly activate the defective Parasite within you to awaken hidden abilities:<BR><BR>\
<DIV>Absorb</DIV>You will vanquish the host of an Active Parasite.<BR>Destroying the body is the only way to ensure its death.<BR><BR>\
<DIV>Intercept Hivemind</DIV>Faintly tune into the thoughts of The Collective Unconsciousness.<BR>90 second cooldown.<BR><BR>\
<DIV>Arm Blade (Once Activated)</DIV>Your arm will become a powerful weapon of its own.<BR>30 second cooldown.<BR><BR>\
<DIV>Hunting Mode (Once Activated)</DIV>Your eyes glow and reveal the locations of those hidden from you.<BR>Toggleable.<BR><BR>\
<DIV>Regenerative Stasis (Once Activated)</DIV>The Parasite within you will regenerate torn and missing flesh.<BR>90 second cooldown.<BR><BR>\
<DIV>Paroxysm (Once Activated)</DIV>A violent rush improves all your capacities.<BR>60 seconds long.<BR>5 minute cooldown.<BR><BR>\
<DIV>Adrenaline Burst (Once Activated)</DIV>The adrenaline in your blood will reinstitute missing energy.<BR>5 minute cooldown.<BR><BR>\
<DIV>Lung Surge (Once Activated)</DIV>Your lungs will massively contract and regain oxygen.<BR>5 minute cooldown."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=hunterhelp;size=500x500")
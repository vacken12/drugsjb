/datum/game_mode/parasite
	name = "Parasite"
	config_tag = "parasite"
	var/mode = 0.0 // 0 = assimilation, 1 = conversion

/datum/game_mode/parasite/announce()
	world << "<HR>"

/datum/game_mode/parasite/proc/get_possible_candidates()
	var/list/candidates = list()
	for(var/mob/new_player/P in world)	if (P.client && P.ready)	candidates += P.mind
	return candidates

/datum/game_mode/parasite/pre_setup()
	var/list/possible_candidates = get_possible_candidates()

	var/list/special_roles = list("Parasite Hunter", "Parasite", "Parasite")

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

/datum/game_mode/parasite/post_setup()
	..()

	if(suspects.len == 3 && traitors.len >= 3)
		suspects[1] = traitors[1].current.name
		suspects[2] = traitors[2].current.name
		suspects[3] = traitors[3].current.name

	for(var/datum/mind/traitor in traitors)
		var/dat = ""

		var/ch_name = ""
		if(suspects.len == 3)
			var/mob/M = (traitors[2].current.name == traitor.current.name) ? traitors[3].current : traitors[2].current
			ch_name += ", along with [chaticon(M)]"

		switch(traitor.special_role)
			if("Parasite Hunter")
				dat += "[SRED]<B>You are THE SAVIOUR.</B><BR>Recently your parents began cooking your favourite meal. \
You began scoring higher on tests. That special someone finally spoke to you. A little girl came crying to you, she lost her parents. You \
knew better. Countless threads on @chan, countless times you were called insane, not because you couldn’t fit in with the riaju, \
but because the ones in control knew you were all too aware.<BR>Conspiracy... That’s what Japan is. That’s what society is.<BR><BR>\
What was discovered in Project-731 was an unsettling truth about <B>The Collective Unconscious</B>. The <B>Parasite</B> that drives the \
masses exists in all of us and only needs to be properly conditioned. The active <B>Parasites</B> have already infiltrated this school. Your \
warpath begins here.<BR><BR>You’ll be called insane, for you know the truth. Act on your knowledge too readily and you may even lose your \
life. But without you, your classmates' lives are all forfeit. It is your mission to terminate the active <B>Parasites</B> before they \
enact <B>The Ultimate Assimilation</B>.[_S]"
				traitor.current.make_hunter()


			if("Parasite")
				dat += "[SRED]<B>We are the COLLECTIVE UNCONSCIOUS.</B><BR>We do not know death, only change, we can not kill each other \
without killing ourselves.<BR>We exist within all of man, but only recently have we begun to feel our limbs move.<BR>One is in this very \
hive, [chaticon(traitor.current)][ch_name].<BR><BR>The other host bodies here remain dormant, and our biology yearns to join with theirs. \
We’ve already discovered a defective part of our whole within <B>[teacher_name]-Sensei</B> and brought the host's end. The likelihood of \
another fault in our unity existing amongst the present hosts is high, dispatch of them just the same if they are discovered.[_S]"
				traitor.current.make_parasite()
				parasite_icons_added(traitor)

		traitor.store_memory("[dat]<HR>")
		traitor.current << dat
		traitor.current << "[SBLU]<I>(Use the <B>(HELP)</B> Command in the <B>[traitor.special_role]</B> Tab for tips.)</I>[_S]"


/mob/proc/make_parasite()
	if(src && src.mind)	src.mind.special_role = "Parasite"
	src.verbs += /mob/proc/parasite_help
	src.verbs += /mob/proc/parasite_energy
	src.verbs += /mob/proc/parasite_lung
	src.verbs += /mob/proc/parasite_lock
	src.verbs += /mob/proc/parasite_fakedeath
	src.verbs += /mob/proc/parasite_hivemind
	src.verbs += /mob/proc/parasite_voice
	src.verbs += /mob/proc/parasite_arm_blade
	src.verbs += /mob/proc/parasite_neurotoxin
	src.verbs += /mob/proc/parasite_thermal
	src.verbs += /mob/proc/parasite_absorb
	src.verbs += /mob/proc/parasite_shapeshift
	src.verbs += /mob/proc/parasite_paroxysm
	src.verbs += /mob/proc/parasite_sting_mute
	src.verbs += /mob/proc/parasite_sting_stun
	src.verbs += /mob/proc/parasite_sting_eyes
	src.verbs += /mob/proc/parasite_sting_explosion
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		H.culprit_points += 10

/mob/proc/make_hunter()
	if(src && src.mind)	src.mind.special_role = "Parasite Hunter"
	src.verbs += /mob/proc/hunter_help
	src.verbs += /mob/proc/hunter_absorb
	src.verbs += /mob/proc/hunter_intercept
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		for(var/A in stats)	H.stat_alt(A, 3)

/////////////////////////////////
//////////////////////////////DNA
/////////////////////////////////
/obj/dna_holder
	name = ""
	var/h_style
	var/s_tone
	var/b_size
	var/d_size
	var/h_col
	var/e_col
	var/hroom

/mob/living/carbon/var/obj/dna_holder/dna

/mob/living/carbon/human/Equip_Rank()
	..()
	var/obj/dna_holder/D = new/obj/dna_holder()
	dna = D
	dna.name = src.real_name
	dna.gender = src.gender
	dna.h_style = src.h_style
	dna.s_tone = src.s_tone
	dna.h_col = src.h_color
	dna.e_col = src.e_color
	dna.hroom = src.homeroom
	dna.desc  = src.description
	spawn(5)
		if(src)
			dna.b_size = src.b_size
			dna.d_size = src.d_size

	absorbed_dna.Add(dna)
/////////////////////////////////
//////////////////////////////ACID SPIT
/////////////////////////////////
/obj/beam/a_laser/neurotoxin
	name = "neurotoxin"
	icon_state = "neurotoxin"
	Bump(atom/A as mob|obj|turf|area)
		playsound(loc, 'sound/jbsounds/parasite_spithit.ogg', 80)
		spawn(0)
			if(A && ishuman(A))
				var/mob/living/carbon/human/H = A
				var/damage = rand(5,8)
				H.toxloss += damage
				H.Weaken(damage)
				H.updatehealth()
				if(H.flash)	flick("acid", H.flash)
			del(src)

/////////////////////////////////
//////////////////////////////ARM BLADE
/////////////////////////////////
/obj/item/weapon/armblade
	name = "arm blade"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pblade"
	attack_type = "CUT"
	force = 13.0
	w_class = 10
	layer = 20
	var/hand = 0.0	// 0: right / 1: left
	hitsound = list('sound/jbsounds/axe1.ogg','sound/jbsounds/axe2.ogg','sound/jbsounds/axe3.ogg')

	attack_hand(mob/user as mob)
		return

	dropped(mob/user as mob)
		if(ishuman(user))
			user.visible_message("[chaticon(user)]'s arm twists and warps back to a recognizable shape.")
			playsound(user.loc, 'sound/jbsounds/parasite_blade1.ogg', 35)
		del(src)
		return
/////////////////////////////////
//////////////////////////////ETC
/////////////////////////////////
/mob/living/carbon/human/proc/try_parasite_power(var/N = 0)
	if( src.culprit_points < N )
		src << "<CENTER>... <I>This vessel has not generated enough Plasma.</I> ...</CENTER>"
		src << sound('sound/jbsounds/vampire_powerup.ogg', volume=25, channel=C_POWERS)
		if(src.flash)	flick("deny",src.flash)
		return 0
	else
		src.culprit_points -= N
		return 1

/mob/proc/parasite_msg(var/msg)
	src << "<BR><CENTER>... <I>[msg]</I> ...</CENTER>"

/mob/living/carbon/human/proc/hunter_regain_consciousness()
	if (src.mind && src.mind.special_role == "Parasite Hunter")
		if(src.culprit_points < 0)	return 0

		for(var/t in organs)
			if (istype(organs[t], /datum/organ/external))
				var/datum/organ/external/E = organs[t]
				E.heal_damage(500,500)

		oxyloss = 0
		toxloss = 0
		if(stat > 0) stat = 0
		health = 100
		updatehealth()
		UpdateDamageIcon()
		paralysis = 0
		weakened = 0
		stunned = 0
		reagents.clear_reagents()
		src << sound('sound/jbsounds/roundstart_parasite.ogg', volume=65)
		src.culprit_points -= 500
		src.hunter_get_powers()
		src.visible_message("[SRED][chaticon(src)] appears to come back to life.[_S]",\
"<CENTER><I>You feel something squirming inside of you, the sensation is repulsive.<BR>Despite the fact you should be dead you feel it, \
revulsion and pain hits you all at once. Your parasite is defective, and yet your hold on the truth solidified something in you.<BR>\
If you joined with them, would you feel so alone? The thought escapes you as you slip past the pull of their chorus.<BR>\
All you have now is your hatred, and your individuality.</I></CENTER>")
		return 1
	return 0

/mob/living/carbon/human/proc/hunter_get_powers()
	if(src.mind && src.mind.special_role == "Parasite Hunter" && !(locate(/mob/proc/hunter_thermal) in src.verbs))
		src.verbs += /mob/proc/hunter_arm_blade
		src.verbs += /mob/proc/hunter_thermal
		src.verbs += /mob/proc/hunter_fakedeath
		src.verbs += /mob/proc/hunter_paroxysm
		src.verbs += /mob/proc/hunter_energy
		src.verbs += /mob/proc/hunter_lung


/datum/game_mode/parasite/proc/parasite_icons_added(datum/mind/N)
	for(var/datum/mind/M in traitors)
		if(M.special_role == "Parasite Hunter")	continue
		if(M.current && M.current.client)	M.current.client.images += image('icons/mob/mob.dmi', loc = N.current, icon_state = "parasite")
		if(N.current && N.current.client)	N.current.client.images += image('icons/mob/mob.dmi', loc = M.current, icon_state = "parasite")
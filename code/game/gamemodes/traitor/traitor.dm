/datum/game_mode/traitor
	name = "Slaughter High"
	config_tag = "culprit"
	var/const/traitors_possible = 4

/datum/game_mode/traitor/announce()
	world << "<HR>"

/datum/game_mode/traitor/pre_setup()
	var/list/possible_traitors = get_possible_traitors()
	var/num_players = 0
	for(var/mob/new_player/P in world)	if(P.client && P.ready)	num_players++

	// stop setup if no possible traitors
	if(!possible_traitors.len)	return 0

	var/i = rand(5)
	var/num_traitors = 1
	num_traitors = max(1, min(round((num_players + i) / 10), traitors_possible))

//	log_game("Number of traitors: [num_traitors]")
//	message_admins("Players counted: [num_players]  Number of traitors chosen: [num_traitors]")

	for(var/j = 0, j < num_traitors, j++)
		var/datum/mind/traitor = pick(possible_traitors)
		traitors += traitor
		possible_traitors.Remove(traitor)

	for(var/datum/mind/traitor in traitors)
		if(!traitor || !istype(traitor))
			traitors.Remove(traitor)
			continue
		if(istype(traitor))
			traitor.special_role = "traitor"
		clock.end_round_targets += traitor

	if(!traitors.len)	return 0
	return 1

/datum/game_mode/traitor/post_setup()
	..()

	for(var/datum/mind/traitor in traitors)
		// accomplice
		var/list/accomplice_candidates = list()
		for(var/mob/living/carbon/human/H in world)
			if(H == traitor.current || !H.client || checktraitor(H) || H.mind.accomplice_to)	continue
			accomplice_candidates += H

		if(accomplice_candidates.len >= 5) //1 traitor, 1 accomplice, 4 (5 - 1) normal players
			traitor.accomplice = pick(accomplice_candidates)
			traitor.accomplice.mind.accomplice_to = traitor.current.real_name
			clock.end_round_targets += traitor.accomplice.mind

		var/dat = "[SRED]<B>You are the Culprit.</B><BR>\
During extracurricular period, you locked the school from the inside and snuffed out the life of <B>[teacher_name]-Sensei</B> for past \
grievances. You had hoped this crime would go unnoticed, but as of now, you have no choice but to assimilate yourself with the other Suspects \
inside the school.[_S]<BR>"

		if(traitor.accomplice)
			dat+="[SRED]Your secondary identity is only known to your accomplice, [chaticon(traitor.accomplice)]. Though you have deceived \
[him(traitor.accomplice)] with pretenses of friendship, [his(traitor.accomplice)] aid will only serve as the means to your ends. Make good \
use, and should [he(traitor.accomplice)] get in your way, choose to properly dispose of [him(traitor.accomplice)].[_S]<BR>"

			var/accomplice_dat = "[SRED]Earlier, you had helped [chaticon(traitor.current)] commit the perfect crime, but despite \
[his(traitor.current)] meticulous planning you failed to destroy the evidence in time. Now, you have no choice but to help \
[him(traitor.current)] get through the night safely. You are to follow all of [his(traitor.current)] infallible instructions.[_S]<BR>"

			traitor.accomplice.mind.store_memory("[accomplice_dat]<HR>")
			traitor.accomplice << accomplice_dat

			if(ishuman(traitor.current) && ishuman(traitor.accomplice) && traitor.accomplice.mind)
				var/mob/living/carbon/human/TC = traitor.current
				var/mob/living/carbon/human/TA = traitor.accomplice

				if(TC.phone && TC.phone.scard && !(replacetext(TA.phonenumber,"-","") in TC.phone.scard.numbers))
					TC.phone.scard.numbers += replacetext(TA.phonenumber,"-","")
					traitor.store_memory("[chaticon(TA)]'s phone number is <B>[TA.phonenumber]</B>.<BR>")

				if(TA.phone && TA.phone.scard && !(replacetext(TC.phonenumber,"-","") in TA.phone.scard.numbers))
					TA.phone.scard.numbers += replacetext(TC.phonenumber,"-","")
					TA.mind.store_memory("[chaticon(TC)]'s phone number is <B>[TC.phonenumber]</B>.<BR>")

		dat+="[SRED]Your <B>supernatural</B> abilities grant you a <B>+5</B> to all stats. Additionally, you can summon \
<I><B>Overseer Kuromaru</B></I> for assistance through tonight's trials. (<I>Call Kuromaru</I> in the <I>Commands</I> tab)[_S]"


		traitor.store_memory("[dat]<HR>")
		traitor.current << dat

		// stat boosts + kuromaru
		if(ishuman(traitor.current))
			var/mob/living/carbon/human/H = traitor.current
			for(var/A in stats)	H.stat_alt(A, 5)
			H.culprit_points = 20
			H.verbs += /mob/living/carbon/human/proc/Call_Kuromaru
			//JB_Report.dm
			if(!suspects.len)	suspects.Add(traitor.current.name)

/datum/game_mode/traitor/proc/get_possible_traitors()
	var/list/candidates = list()
	for(var/mob/new_player/player in world)
		if (player.client && player.ready)
			if(player.preferences.be_syndicate)
				candidates += player.mind

	if(candidates.len < 1)
		for(var/mob/new_player/player in world)
			if (player.client && player.ready)
				candidates += player.mind

	return candidates

/datum/game_mode/traitor/proc/get_mob_list()
	var/list/mobs = list()
	for(var/mob/living/player in world)
		if (player.client)
			mobs += player
	return mobs

/datum/game_mode/traitor/proc/pick_human_name_except(excluded_name)
	var/list/names = list()
	for(var/mob/living/player in world)
		if (player.client && (player.real_name != excluded_name))
			names += player.real_name
	if(!names.len)
		return null
	return pick(names)
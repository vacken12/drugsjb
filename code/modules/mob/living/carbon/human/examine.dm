/mob/living/carbon/human/examine()
	if(!..())	return
	if(istype(wear_suit,/obj/item/clothing/suit/robe) || istype(head,/obj/item/clothing/head/hood))
		usr << "<B><I><FONT COLOR=#404040>Something about this figure makes you feel uneasy.</FONT></I></B>"
		return
	else if(src.disguised_as_kumakuro())
		usr << "<B>This is \icon[src.stand_icon] Kumakuro.</B><BR>\
		<I>A cute mascot character that you think you saw hanging off a classmates' bag before...</I>"
		return

	usr << "[SBLU][src == usr ? "It's me," : "This is"] [chaticon(src)]![_S]"

	var/t_his = "its"
	var/t_he  = "It"
	var/t_hes = "It's"
	var/t_has = "It has"
	if (!(mutations & 64))
		if (src == usr)
			t_his = "my"
			t_he  = "I"
			t_hes = "I'm"
			t_has = "I have"
		else if (gender == MALE)
			t_his = "his"
			t_he  = "He"
			t_hes = "He's"
			t_has = "He has"
		else if (gender == FEMALE)
			t_his = "her"
			t_he  = "She"
			t_hes = "She's"
			t_has = "She has"

	if (head)
		if (head.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[head] <B>[head.name]</B> on [t_his] head![_S]"
		else
			usr << "	[t_has] \icon[head] <B>\a [head]</B> on [t_his] head."

	if (ears && !istype(ears,/obj/item/clothing/ears/earpiece))
		if (ears.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[ears] <B>[ears.name]</B> on [t_his] ear![_S]"
		else
			usr << "	[t_has] a \icon[ears] <B>\a [ears]</B> on [t_his] ear."

	if (glasses)
		if (glasses.blood_DNA)
			usr << "[SRED]	[t_has] bloody \icon[glasses] <B>[glasses.name]</B> over [t_his] eyes![_S]"
		else
			usr << "	[t_has] \icon[glasses] <B>\a [glasses]</B> over [t_his] eyes."

	if (wear_mask)
		if (wear_mask.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[wear_mask] <B>[wear_mask.name]</B> on [t_his] face![_S]"
		else
			usr << "	[t_has] \icon[wear_mask] <B>\a [wear_mask]</B> on [t_his] face."

	if (wear_suit)
		if (wear_suit.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[wear_suit] <B>[wear_suit.name]</B> on![_S]"
		else
			usr << "	[t_has] \icon[wear_suit] <B>\a [wear_suit]</B> on."

	if (w_uniform)
		if (w_uniform.blood_DNA)
			usr << "[SRED]	[t_hes] wearing a bloody \icon[w_uniform] <B>[w_uniform.name]</B>![_S]"
		else
			usr << "	[t_hes] wearing \icon[w_uniform] <B>\a [w_uniform]</B>."

	if (trousers)
		if (trousers.blood_DNA)
			usr << "[SRED]	[t_hes] wearing a bloody \icon[trousers] <B>[trousers.name]</B>![_S]"
		else
			usr << "	[t_hes] wearing \icon[trousers] <B>\a [trousers]</B>."

	if (l_hand)
		if (l_hand.blood_DNA)
			usr << "[SRED]	[t_hes] holding a bloody \icon[l_hand] <B>[l_hand.name]</B> in [t_his] left hand![_S]"
		else
			usr << "	[t_hes] holding \icon[l_hand] <B>\a [l_hand]</B> in [t_his] left hand."

	if (r_hand)
		if (r_hand.blood_DNA)
			usr << "[SRED]	[t_hes] holding a bloody \icon[r_hand] <B>[r_hand.name]</B> in [t_his] right hand![_S]"
		else
			usr << "	[t_hes] holding \icon[r_hand] <B>\a [r_hand]</B> in [t_his] right hand."

	if (neck)
		if (neck.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[neck] <B>[neck.name]</B> around [t_his] neck![_S]"
		else
			usr << "	[t_has] \icon[neck] <B>\a [neck]</B> around [t_his] neck."

		if(istype(neck,/obj/item/clothing/neck/collar) && (usr != src || (usr == src && locate(/obj/reflection) in src.loc)))
			var/obj/item/clothing/neck/collar/C = neck
			usr << "		<B>The number on it reads:</B> [SRED][C.counter][_S]."

	if (belt)
		if (belt.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[belt] <B>[belt.name]</B> around [t_his] waist![_S]"
		else
			usr << "	[t_has] \icon[belt] <B>\a [belt]</B> around [t_his] waist."

	if (l_shoe)
		if (l_shoe.blood_DNA)	usr << "[SRED]	[t_has] a bloody \icon[l_shoe] <B>[l_shoe.name]</B> on [t_his] left foot![_S]"
		else	usr << "	[t_has] \icon[l_shoe] <B>\a [l_shoe]</B> on [t_his] left foot."
	else if(l_sock)
		if (l_sock.blood_DNA)	usr << "[SRED]	[t_has] a bloody \icon[l_sock] <B>[l_sock.name]</B> on [t_his] left foot![_S]"
		else	usr << "	[t_has] \icon[l_sock] <B>\a [l_sock]</B> on [t_his] left foot."

	if (r_shoe)
		if (r_shoe.blood_DNA)	usr << "[SRED]	[t_has] a bloody \icon[r_shoe] <B>[r_shoe.name]</B> on [t_his] right foot![_S]"
		else	usr << "	[t_has] \icon[r_shoe] <B>\a [r_shoe]</B> on [t_his] right foot."
	else if(r_sock)
		if (r_sock.blood_DNA)	usr << "[SRED]	[t_has] a bloody \icon[r_sock] <B>[r_sock.name]</B> on [t_his] right foot![_S]"
		else	usr << "	[t_has] \icon[r_sock] <B>\a [r_sock]</B> on [t_his] right foot."

	if (l_glove)
		if (istype(l_glove,/obj/item/clothing/gloves/blood))
			usr << "[SRED]	[t_has] blood on [t_his] left hand![_S]"
		else if (l_glove.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[l_glove] <B>[l_glove.name]</B> on [t_his] left hand![_S]"
		else
			usr << "	[t_has] \icon[l_glove] <B>\a [l_glove]</B> on [t_his] left hand."

	if (r_glove)
		if (istype(r_glove,/obj/item/clothing/gloves/blood))
			usr << "[SRED]	[t_has] blood on [t_his] right hand![_S]"
		else if (r_glove.blood_DNA)
			usr << "[SRED]	[t_has] a bloody \icon[r_glove] <B>[r_glove.name]</B> on [t_his] left hand![_S]"
		else
			usr << "	[t_has] \icon[r_glove] <B>\a [r_glove]</B> on [t_his] left hand."

	if (flammable)
		usr << "[SRED]	<I>[t_hes] covered in something flammable.</I>[_S]"

	for (var/t in organs)
		if(src.organs[t] && istype(src.organs[t],/datum/organ/external))
			var/datum/organ/external/E = src.organs[t]
			if(E.bandages)		usr << "[SGRN]	<I>[capitalize(t_his)] [parse_zone(E.name)] is bandaged.</I>[_S]"
			else if(E.bleeding)	usr << "[SRED]	<I>[capitalize(t_his)] [parse_zone(E.name)] is bleeding.</I>[_S]"
			else continue

	if (is_jittery)
		switch(jitteriness)
			if(300 to INFINITY)		usr << "[SRED]	<I>[t_hes] violently convulsing.</I>[_S]"
			if(200 to 300)			usr << "[SRED]	<I>[t_he] looks extremely jittery.</I>[_S]"
			if(100 to 200)			usr << "[SRED]	<I>[t_hes] twitching ever so slightly.</I>[_S]"

	if (handcuffed)					usr << "[SRED]	<I>[t_hes] \icon[handcuffed] restrained!</I>[_S]"

	if (!trousers && !wear_suit && uwear)
		usr << "[SRED]	<I>[t_has] [t_his] [istype(uwear, /obj/item/weapon/underwear/pantsu) ? "pantsu" : "underwear"] out!</I>[_S]"

	if (stat == 2 || parasite_death)
		usr << "[SRED]	<I>[t_hes] limp and unresponsive, with a dull lifeless look in [t_his] eyes.</I>[_S]"
		if(iscarbon(usr))
			var/mob/living/carbon/C = usr
			C.denpa_up(0.05, 0.25)
	else if (src != usr)
		if (bruteloss)
			if (bruteloss < 30)		usr << "[SRED]	<I>[t_he] looks slightly injured!</I>[_S]"
			else					usr << "[SRED]	<I>[t_he] looks <B>severely</B> injured!</I>[_S]"
		if (fireloss)
			if (fireloss < 30)		usr << "[SRED]	<I>[t_he] looks slightly burned!</I>[_S]"
			else					usr << "[SRED]	<I>[t_he] looks <B>severely</B> burned!</I>[_S]"
		if (key && !client)			usr << "[SRED]	<I>[t_he] looks completely catatonic. I hope [lowertext(t_he)]'s OK.</I>[_S]"
		if (stat == 1)				usr << "[SRED]	<I>[t_he] seems to be unconscious.</I>[_S]"



	if (usr.mind && usr.mind.hate == name)
		usr << "[SRED] 	<B><I>I HATE [uppertext(him(src))]!</I></B>[_S]"

	if (usr.mind && mind && real_name == name && usr.mind.relations[real_name])
		if(usr.mind.relations[real_name] != "Secret Admirer")	usr << "[SGRN] 	<I>[t_he]'s my [usr.mind.relations[real_name]].</I>[_S]"

	if (mind && usr.mind && usr.mind.assigned_role == "Suicide Club" && mind.assigned_role == "Suicide Club")
		usr << "[SGRN] 	<I>We're both in the Suicide Club.</I>[_S]"

	if (istype(machine, /obj/machinery/door) && usr != src)
		usr << "[SGRN] 	<I>[t_he] seems to be eavesdropping through the door.</I>[_S]"

	if (organs_written.len && (usr != src || (usr == src && locate(/obj/reflection) in src.loc) ) )
		if(organs_written["head"]  && !is_covered("face"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["head"]]\" on [t_his] face.</I>[_S]"

		if(organs_written["chest"] && !is_covered("chest"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["chest"]]\" on [t_his] chest.</I>[_S]"

		if(organs_written["groin"] && !is_covered("groin"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["groin"]]\" on [t_his] groin.</I>[_S]"

		if(organs_written["r_arm"] && !is_covered("r_arm"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["r_arm"]]\" on [t_his] right arm.</I>[_S]"

		if(organs_written["r_hand"] && !is_covered("r_hand"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["r_hand"]]\" on [t_his] right hand.</I>[_S]"

		if(organs_written["r_leg"] && !is_covered("r_leg"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["r_leg"]]\" on [t_his] right leg.</I>[_S]"

		if(organs_written["r_foot"] && !is_covered("r_foot"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["r_foot"]]\" on [t_his] right foot.</I>[_S]"

		if(organs_written["l_arm"] && !is_covered("l_arm"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["l_arm"]]\" on [t_his] left arm.</I>[_S]"

		if(organs_written["l_hand"] && !is_covered("l_hand"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["l_hand"]]\" on [t_his] left hand.</I>[_S]"

		if(organs_written["l_leg"] && !is_covered("l_leg"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["l_leg"]]\" on [t_his] left leg.</I>[_S]"

		if(organs_written["l_foot"] && !is_covered("l_foot"))
			usr << "[SGRN] 	<I>[t_has] \"[organs_written["l_foot"]]\" on [t_his] left foot.</I>[_S]"

	if (src.bugged && ishuman(usr) && (usr != src || (usr == src && locate(/obj/reflection) in src.loc)))
		var/mob/living/carbon/human/Z = usr
		if(prob(Z.get_stat("INT")) || (usr.mind && usr.mind.special_role == "B.G.S. Agent") )
			usr << "[SRED]	<I>[t_hes] <a href=\"byond://?src=\ref[src];bugged=1\">bugged!</A></I>[_S]"

	if (ishuman(usr) && usr != src && real_name == name)
		var/mob/living/carbon/human/H = usr
		if (description)										usr << "[SGRN]	<I>[description]</I>[_S]"
		if (special  == "KENDO CLUB" && special == H.special)	usr << "[SGRN] 	<I>We're both in the Kendo Club.</I>[_S]"
		if (homeroom && homeroom == H.homeroom)					usr << "[SGRN] 	<I>We both study at [homeroom].</I>[_S]"
		if (istype(H.glasses, /obj/item/clothing/glasses/thermal))
			usr << "[SGRN] 	<I>[capitalize(his(src))] Power Reading reads: <B>[SRED][get_stat("POW")][_S]</B> / <B>[SRED][get_stat("HEC")]\
[_S]</B> / <B>[SRED][get_stat("INT")][_S]</B> / <B>[SRED][get_stat("STA")][_S]</B> / <B>[SRED][get_stat("HT")][_S]</B>"

	return 1
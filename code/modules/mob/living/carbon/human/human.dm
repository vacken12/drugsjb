var/list/humans = list()
var/list/bloody_inhands = list("billhook","switchblade1","bat","bat_nails","bat_metal","bat_metal_nails","plank","plank_nails","axenew",\
"shinai","hammer","hammer_nails","bentpipe","chainsaw0","chainsaw1","katana","cleaver","pblade","boxcutter1","beartrap1","crowbar")


/mob/living/carbon/human/New()
	var/datum/reagents/R = new/datum/reagents(1000)
	reagents = R
	R.my_atom = src

	stat_POW = gender == MALE ? rand(10,13) : rand(8,9)
	stat_INT = rand(10,15)
	stat_HEC = rand(9,14)
	stat_HT  = rand(9,13) + (gender == MALE ? 1 : 0)
	stat_STA = rand(8,12)

	for(var/E in list("chest","groin","head","l_arm","r_arm","l_hand","r_hand","l_leg","r_leg","l_foot","r_foot"))
		var/limb_type = text2path("/datum/organ/external/[E]")
		if(ispath(limb_type))	src.organs[E] = new limb_type(src)

	humans[real_name] = src.headicon()

	spawn (1)
		if(!src.stand_icon)	src.stand_icon = new /icon('icons/mob/human.dmi', "body_[(src.gender == FEMALE) ? "f" : "m"]")
		if(!src.lying_icon)	src.lying_icon = flip_icon(stand_icon)
		src.icon = src.stand_icon

		update_clothing()
		update_body() /*JB*/
		update_energy(5000)

		humans[real_name] = src.headicon()

/mob/living/carbon/human/Bump(atom/movable/AM as mob|obj, yes)
	if (!yes || src.now_pushing)	return
	src.now_pushing = 1
	if (ismob(AM))
		var/mob/tmob = AM
		for(var/obj/item/weapon/grab/G in tmob.grabbed_by)
			src.now_pushing = 0
			return
		if(tmob.a_intent == "help" && src.a_intent == "help" && tmob.canmove && src.canmove && !throwing)
			var/turf/oldloc = src.loc
			src.loc = tmob.loc
			tmob.loc = oldloc
			src.now_pushing = 0
			return
	src.now_pushing = 0
	spawn(0)
		..()
		if (istype(AM, /atom/movable) && !src.now_pushing)
			var/mob/living/carbon/human/H
			if(ishuman(AM))
				H = AM
				if(prob(10))	src.friendly_approach(H)
				var/bonus = 1.15 * (((src.get_stat("POW") - H.get_stat("POW")) > 0) ? src.get_stat("POW") - H.get_stat("POW") : 0)
				if(rand(H.get_stat("POW"),H.get_stat("POW")*2) >= rand(src.get_stat("POW")/3,bonus+src.get_stat("POW")*1.25)) return
			src.now_pushing = 1
			if (!AM.anchored && !istype(AM,/obj/container/classdesk))
				if(step(AM, get_dir(src, AM)))
					if(H)
						src.approach_animation(H)
						src.visible_message("[SBLU][chaticon(src)] pushes [chaticon(H)] out of the way.[_S]",\
						"[SGRN]<I>You push [chaticon(H)] out of the way.</I>[_S]")
			src.now_pushing = null
		return
	return

/mob/living/carbon/human/movement_delay()
	var/tally = 0

	var/health_deficiency = src.health == 0 ? 75 : (100 - src.health)
	var/l_leg_penalty = 0.0
	var/r_leg_penalty = 0.0

	if(src.organs["l_leg"] && istype(src.organs["l_leg"],/datum/organ/external/))
		var/datum/organ/external/LL = src.organs["l_leg"]
		l_leg_penalty = LL.brute_dam / 35
		if(istype(src.l_shoe,/obj/item/weapon/beartrap))	l_leg_penalty += 4.0

	if(src.organs["r_leg"] && istype(src.organs["r_leg"],/datum/organ/external/))
		var/datum/organ/external/RL = src.organs["r_leg"]
		r_leg_penalty = RL.brute_dam / 35
		if(istype(src.r_shoe,/obj/item/weapon/beartrap))	r_leg_penalty += 4.0

	if(locate(/obj/item/weapon/twohanded/chair) in src)	tally += 3.0

	if(istype(src.pulling,/obj/container/classdesk))	tally += 3.0

	if(ishuman(src.pulling))
		var/mob/M = src.pulling
		if(M.lying)										tally += 4.0

	if(locate(/obj/item/weapon/grab) in src)			tally += 4.0

	if(istype(loc,/turf/unsimulated/floor/pool))	tally += max(0, 3 / (get_stat("STA") / 20))

	if(health_deficiency > 15) 		tally += 1.5 - (0.02*health_deficiency)
	if(l_leg_penalty) 				tally += l_leg_penalty
	if(r_leg_penalty) 				tally += r_leg_penalty
	if(!organs["l_foot"])			tally += 3.0
	if(!organs["r_foot"])			tally += 3.0
	if(weakened)					tally += 5.0*weakened
	if(src.health <= 0)				tally += 9.0
	if(src.r_shoe && src.r_shoe)	tally += -1.0

	return tally

/mob/living/carbon/human/Stat()
	..()
	statpanel("Status")

	if(sleeping)
		stat(null, "ZzzzZZZZZzzzzZZZZzzz...")
	else if (stat)
		stat(null, "... ... ... ... ... ... ... ...")
		if(mind && mind.special_role == "Parasite")		stat(null, "This vessel holds [culprit_points] units of Plasma.")
	else
		stat(null, "My name is [src.real_name].")
		stat(null, "I [src.real_name == "Boy A" ? "used to " : ""]study [homeroom ? "in [homeroom]" : "at JB High"].")
		if(mind)
			switch(mind.special_role)
				if("Dead Apostle")	stat(null, "I have [culprit_points*10]mL of Student blood stored.")
				if("Parasite")		stat(null, "This vessel holds [culprit_points] units of Plasma.")
				if("traitor")		stat(null, "Tonight, I'll get blood on my hands.")
			if(mind.accomplice_to)	stat(null, "My life depends on [mind.accomplice_to]'s success.")
		if(src.color == "#00c000")	stat(null, "I'm green!")
		if(istype(src.loc.loc,/area) && !src.blinded)
			var/beforetext = "at the "
			if(istype(src.loc.loc,/area/school/classroom))	beforetext = "in "
			if(src.loc.loc.name == "Outside")	beforetext = ""
			stat(null, "I am currently [beforetext][src.loc.loc.name].")
			if(istype(src.loc.loc,/area/school/sauna) || istype(src.loc.loc,/area/school/freezer))
				var/word = "comfortable"
				switch(src.bodytemperature)
					if(-INFINITY to 302.0)	word = "dead"
					if(302.0 to 305.0)	word = "freezing"
					if(305.0 to 306.0)	word = "freezing"
					if(306.0 to 308.5)	word = "very cold"
					if(308.5 to 309.0)	word = "cold"
					if(309.0 to 309.5)	word = "chilly"
					if(309.5 to 311.5)	word = "comfortable"
					if(311.5 to 313.5)	word = "warm"
					if(313.5 to 315.5)	word = "sweaty"
					if(315.5 to 317.5)	word = "hot"
					if(317.5 to 319.5)	word = "very hot"
					if(319.5 to 320.5)	word = "feverish"
					if(320.5 to INFINITY)	word = "like I'm burning"
				stat(null, "I feel [word].")
			if(src.flammable)	stat(null, "I'm covered in something flammable.")
		if(src.disabilities & 1 && !src.glasses)	stat(null, "I need my glasses!!!")

	stat(null, "------------Stats-------------")
	stat(null, "Power:		[src.stat_POW + src.stat_debuffs["POW"]]")
	stat(null, "H&I-Coord.:	[src.stat_HEC + src.stat_debuffs["HEC"]]")
	stat(null, "Intellect.:	[src.stat_INT + src.stat_debuffs["INT"]]")
	stat(null, "Staying Power:	[src.stat_STA + src.stat_debuffs["STA"]]")
	stat(null, "Hormonal T.:	[src.stat_HT + src.stat_debuffs["HT"]]")
	stat(null, "---------------------------------")

/mob/living/carbon/human/u_equip(obj/item/W as obj)
	if (W == src.wear_suit)			src.wear_suit = null
	else if (W == src.w_uniform)	src.w_uniform = null
	else if (W == src.trousers)
		W = src.phone
		if (W)	src.drop_from_slot(W)
		W = src.wallet
		if (W)	src.drop_from_slot(W)
		W = src.belt
		if (W)	src.drop_from_slot(W)
		src.trousers = null
	else if (W == src.glasses)		src.glasses = null
	else if (W == src.head)
		src.head = null
		if(istype(W,/obj/item/clothing/head/kumakuro))
			src.stand_icon = null
			src.lying_icon = null
	else if (W == src.ears)			src.ears = null
	else if (W == src.belt)			src.belt = null
	else if (W == src.wallet)		src.wallet = null
	else if (W == src.neck)			src.neck = null
	else if (W == src.l_sock)		src.l_sock = null
	else if (W == src.r_sock)		src.r_sock = null
	else if (W == src.l_shoe)		src.l_shoe = null
	else if (W == src.r_shoe)		src.r_shoe = null
	else if (W == src.l_glove)		src.l_glove = null
	else if (W == src.r_glove)		src.r_glove = null
	else if (W == src.uwear)		src.uwear = null
	else if (W == src.wear_mask)	src.wear_mask = null
	else if (W == src.phone)		src.phone = null
	else if (W == src.back)			src.back = null
	else if (W == src.handcuffed)	src.handcuffed = null
	else if (W == src.r_hand)		src.r_hand = null
	else if (W == src.l_hand)		src.l_hand = null
	update_clothing()

/mob/living/carbon/human/db_click(text, obj/screen/sobj)
	var/obj/item/W = src.equipped()
	var/emptyHand = (W == null)
	if (sobj && !istype(sobj,/obj/screen))	sobj = null
	if (!emptyHand && !istype(W, /obj/item))	return
	if (emptyHand)
		usr.next_move = usr.prev_move
		usr:lastDblClick -= 3
	switch(text)
		if("Face")
			if (src.wear_mask)
				if (emptyHand)	src.wear_mask.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_FACE)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.wear_mask = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Back")
			if (src.back)
				if (emptyHand)	src.back.DblClick()
				return
			if (W && W.flags & ONBACK)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.back = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
				return
		if("Jacket")
			if (src.wear_suit)
				if (emptyHand)	src.wear_suit.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_OCLOTHING)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.wear_suit = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Belt")
			if (src.belt)
				if (emptyHand)	src.belt.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_BELT)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.belt = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Neckwear")
			if (src.neck)
				if (emptyHand)	src.neck.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_NECK)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.neck = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Left Sock")
			if (!organs["l_foot"])
				src << "[SRED]<I>My foot! I-It's gone!</I>[_S]"
				return
			if (src.l_sock)
				if (emptyHand)	src.l_sock.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_SOCK)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.l_sock = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Right Sock")
			if (!organs["r_foot"])
				src << "[SRED]<I>My foot! I-It's gone!</I>[_S]"
				return
			if (src.r_sock)
				if (emptyHand)	src.r_sock.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_SOCK)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.r_sock = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Left Shoe")
			if (!organs["l_foot"])
				src << "[SRED]<I>My foot! I-It's gone!</I>[_S]"
				return
			if (src.l_shoe)
				if (emptyHand)	src.l_shoe.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_SHOE)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.l_shoe = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Right Shoe")
			if (!organs["r_foot"])
				src << "[SRED]<I>My foot! I-It's gone!</I>[_S]"
				return
			if (src.r_shoe)
				if (emptyHand)	src.r_shoe.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_SHOE)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.r_shoe = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Left Glove")
			if (!organs["l_hand"])
				src << "[SRED]<I>My hand! I-It's gone!</I>[_S]"
				return
			if (src.l_glove)
				if (emptyHand)	src.l_glove.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_HAND)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.l_glove = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Right Glove")
			if (!organs["r_hand"])
				src << "[SRED]<I>My hand! I-It's gone!</I>[_S]"
				return
			if (src.r_glove)
				if (emptyHand)	src.r_glove.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_HAND)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.r_glove = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Underwear")
			if (src.uwear)
				if (emptyHand)	src.uwear.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_UNDY)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.uwear = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Eyewear")
			if (src.glasses)
				if (emptyHand)	src.glasses.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_EYES)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.glasses = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Hat")
			if (src.head)
				if (emptyHand)	src.head.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_HEAD)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.head = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Ears")
			if (src.ears)
				if (emptyHand)	src.ears.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_EARS)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.ears = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Uniform")
			if (src.w_uniform)
				if (emptyHand)	src.w_uniform.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 3, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_UNIFORM)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.w_uniform = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 3, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Bottomwear")
			if (!organs["l_leg"] && !organs["r_leg"])
				src << "[SRED]MY LEGS![_S]"
				return
			if (src.trousers)
				if (emptyHand)	src.trousers.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 3, easing = SINE_EASING)
				return
			if (W && W.slot_flags & SLOT_TROUSERS)
				if(W.can_put_on(src, text, sobj))
					src.u_equip(W)
					src.trousers = W
					W.equipped(src, text)
				if (sobj)		animate(sobj, transform = null, color=null, time = 3, easing = SINE_EASING)
			else if(sobj)
				sobj.error(src)
				if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
		if("Phone")
			if (src.phone)
				if (emptyHand)	src.phone.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (!istype(W, /obj/item/weapon/phone) || !src.trousers)
				if(sobj)
					if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
					sobj.error(src)
				return
			if(istype(W, /obj/item/weapon/phone))
				var/obj/item/weapon/phone/P = W
				if(P.open)
					src << "[SMAG]The [chaticon(W,1)] won't fit![_S]"
					sobj.error(src)
					return
			src.u_equip(W)
			src.phone = W
			W.equipped(src, text)
		if("Left Pocket")
			if (src.trousers)
				if(src.trousers.l_pock)
					if(emptyHand)	src.trousers.l_pock.show_to(src)
					else			src.trousers.l_pock.attackby(W, src)
				else
					src << "[SMAG]My [chaticon(src.trousers)] doesn't have a left pocket![_S]"
					sobj.error(src)
					return
			else
				if(emptyHand)	src << "[SMAG]I have no pockets![_S]"
				else			src << "[SMAG]I'm not going to put that there!![_S]"
				sobj.error(src)
				return
		if("Right Pocket")
			if (src.trousers)
				if(src.trousers.r_pock)
					if(emptyHand)	src.trousers.r_pock.show_to(src)
					else			src.trousers.r_pock.attackby(W, src)
				else
					src << "[SMAG]My [chaticon(src.trousers)] doesn't have a right pocket![_S]"
					sobj.error(src)
					return
			else
				if(emptyHand)	src << "[SMAG]I have no pockets![_S]"
				else			src << "[SMAG]I'm not going to put that there!![_S]"
				sobj.error(src)
				return
		if("Wallet")
			if (src.wallet)
				if (emptyHand)	src.wallet.DblClick()
				if (sobj)		animate(sobj, transform = null, color=null, time = 2, easing = SINE_EASING)
				return
			if (!istype(W, /obj/item/weapon/storage/wallet) || !src.trousers)
				if(sobj)
					if(W)	src << "[SMAG]The [chaticon(W,1)] doesn't go there![_S]"
					sobj.error(src)
				return
			src.u_equip(W)
			src.wallet = W
			W.equipped(src, text)
			if (sobj)		animate(sobj, transform = null, color=null, time = 3, easing = SINE_EASING)

	update_clothing()

	return

/mob/living/carbon/human/Move(a, b, flag)
	if (src.buckled)		return
	if (src.restrained())	src.pulling = null
	var/rem_dir = src.dir
	var/rem_loc = src.loc
	var/obj/item/weapon/grab/G1 = locate(/obj/item/weapon/grab) in src

	var/t7 = 1
	if (src.restrained())	for(var/mob/M in range(src, 1))	if (M.pulling == src && M.stat == 0 && !M.restrained())	t7 = null
	if ((t7 && (src.pulling && ((get_dist(src, src.pulling) <= 1 || src.pulling.loc == src.loc) && (src.client && src.client.moving)))))
		var/turf/T = src.loc
		. = ..()

		if (src.pulling && src.pulling.loc)
			if(!( isturf(src.pulling.loc) ))
				src.pulling = null
				return
			else
				if(Debug)
					diary <<"src.pulling disappeared? at [__LINE__] in mob.dm - src.pulling = [src.pulling]"
					diary <<"REPORT THIS"

		if(src.pulling && src.pulling.anchored)
			src.pulling = null
			return

		if (!src.restrained())
			var/diag = get_dir(src, src.pulling)
			if ((diag - 1) & diag)
			else
				diag = null
			if ((get_dist(src, src.pulling) > 1 || diag))
				if (ismob(src.pulling))
					var/mob/M = src.pulling
					var/ok = 1
					if (locate(/obj/item/weapon/grab, M.grabbed_by))
						if (prob(75))
							var/obj/item/weapon/grab/G = pick(M.grabbed_by)
							if (isgrab(G))
								M.visible_message("[SRED][G.affecting] has been pulled from [G.assailant]'s grip by [src].[_S]")
								del(G)
						else	ok = 0
						if (locate(/obj/item/weapon/grab, M.grabbed_by.len))	ok = 0
					if (ok)
						var/t = M.pulling
						M.pulling = null

						var/mob/living/carbon/human/H = src.pulling
						H.drag_dir = get_dir(src.pulling.loc, T)
						step(src.pulling, get_dir(src.pulling.loc, T))
						M.pulling = t
				else
					if (src.pulling)
						step(src.pulling, get_dir(src.pulling.loc, T))
	else
		src.pulling = null
		. = ..()

	if(G1 && ishuman(G1.affecting))	G1.affecting:drag_dir = get_dir(G1.affecting.loc, rem_loc)

	//blood trailing here
	if (ishuman(src.pulling) || G1)
		var/mob/living/carbon/human/H = G1 ? G1.affecting : src.pulling
		var/b_loc = G1 ? rem_loc : H.loc
		if(H)
			if(H.lying && H.organs_bleeding.len && !istype(b_loc,/turf/unsimulated/floor/pool) && !(locate(/obj/decal/cleanable) in b_loc))
				var/argdir = get_dir(rem_loc, src.loc)
				var/newdir = H.drag_dir | argdir

				if		(argdir == NORTH && newdir == NORTHEAST)	newdir = SOUTHWEST
				else if (argdir == NORTH && newdir == NORTHWEST)	newdir = SOUTHEAST
				else if (argdir == SOUTH && newdir == SOUTHEAST)	newdir = NORTHWEST
				else if (argdir == SOUTH && newdir == SOUTHWEST)	newdir = NORTHEAST

				var/obj/O = new/obj/decal/cleanable/bloodfx(b_loc)
				O.dir = newdir ? newdir : argdir

				for(var/t in H.organs_bleeding)
					if (istype(H.organs_bleeding[t], /datum/organ/external))
						var/datum/organ/external/E = H.organs_bleeding[t]
						if(E.bleeding)	E.bleeding(1)

	if ((src.s_active && !( s_active in src.contents ) ))	src.s_active.close(src)

	if(fix_dir)	src.dir = rem_dir

	for(var/mob/living/carbon/human/H in oview(1, src))	H.update_vision_cone()
	update_vision_cone()

	return

/* visual footsteps */
/mob/living/Move(NewLoc, direct)
	. = ..()
	if(.)	for(var/client/C in in_vision_cones)	if(!src in C.mob.hidden_mobs)	in_vision_cones.Remove(C)


/mob/living/carbon/human/update_clothing()
	..()

	if (src.monkeyizing)	return

	src.overlays = null

	if (src.gender == FEMALE)
		if (!b_size)
			var/list/L = list("A","A","A","A","A","B","B","B","B","B","B","B","B","C","C","C","C","D","D","D","D")
			if(prob(50))	L.Add("E")
			b_size = pick(L)
			if(real_name == "Eiko Grosse")	b_size = "E"
		if (!(src.mind && src.mind.special_role == "Ghoul") && !(src.mutations & 64) && !src.on_fire && \
		!istype(src.wear_suit,/obj/item/clothing/suit/robe))
			var/icon/tits_icon = icon('icons/mob/mob.dmi', b_size)

			if(s_tone >= 0) tits_icon.Blend(rgb( s_tone,   s_tone,   s_tone), ICON_ADD)
			else			tits_icon.Blend(rgb(-s_tone,  -s_tone,  -s_tone), ICON_SUBTRACT)

			src.overlays += image(!lying ? tits_icon : flip_icon(tits_icon))
	else if (!d_size)
		d_size = rand(1,20)

	if (src.mind && src.mind.special_role == "Ghoul")
		var/icon/ghou_icon = icon('icons/mob/mob.dmi', "ghoul[src.gender == MALE ? "M" : "F"]")
		src.overlays += image(!lying ? ghou_icon : flip_icon(ghou_icon))

	if(src.organs_written.len)
		for(var/A in src.organs_written)
			var/icon/writ_icon = icon('icons/mob/human_writing.dmi', A)
			src.overlays += image(!lying ? writ_icon : flip_icon(writ_icon))

	if (src.on_fire)
		var/icon/fire_icon = icon('icons/mob/mob.dmi', "onfire")
		src.overlays += image(!lying ? fire_icon : flip_icon(fire_icon))

	if(!src.stand_icon || !src.lying_icon)		src.update_body()

	if(src.buckled)
		if(istype(src.buckled, /obj/stool/bed))	src.lying = 1
		else									src.lying = 0

	if (!src.trousers)
		for (var/obj/item/thing in list(src.phone, src.belt, src.wallet))	if (thing)	src.drop_from_slot(thing)

	if (src.lying)
		src.icon = src.lying_icon
		src.overlays += src.body_lying
	else
		src.icon = src.stand_icon
		src.overlays += src.body_standing

	for(var/T in organs)
		if(istype(organs[T],/datum/organ/external))
			var/datum/organ/external/E = organs[T]
			if(E.bandages)
				var/icon/limb_icon = icon('icons/mob/human_bandage.dmi', "[E.name][(src.gender == FEMALE) ? "_f" : "_m"]")
				src.overlays += image(!lying ? limb_icon : flip_icon(limb_icon))

	//Underwear
	if (src.uwear)
		uwear.screen_loc = ui_uwear
		//MAGIC PANTSU
		if(!src.trousers && (istype(src.w_uniform,/obj/item/clothing/under/leotard) || istype(src.w_uniform,/obj/item/clothing/under/swimsuit)))
		else
			var/icon/uwer_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_uwear.dmi' : 'icons/mob/H_M_uwear.dmi', src.uwear.icon_state)
			if(src.uwear.bra && src.gender == FEMALE)
				var/iconpath = 'icons/misc/F_bra_B.dmi'
				switch(b_size)
					if("A")	iconpath = 'icons/misc/F_bra_A.dmi'
					if("C")	iconpath = 'icons/misc/F_bra_C.dmi'
					if("D")	iconpath = 'icons/misc/F_bra_D.dmi'
					if("E")	iconpath = 'icons/misc/F_bra_E.dmi'
				var/icon/bra_icon = icon(iconpath, src.uwear.icon_state)
				uwer_icon.Blend(bra_icon, ICON_OVERLAY)
			var/image/I = image(!lying ? uwer_icon : flip_icon(uwer_icon))
			I.color = src.uwear.color
			src.overlays += I

	//Left Sock
	if (src.l_sock)
		l_sock.screen_loc = ui_lsock
		var/icon/lsoc_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_lsock.dmi' : 'icons/mob/H_M_lsock.dmi', src.l_sock.icon_state)
		var/image/I = image(!lying ? lsoc_icon : flip_icon(lsoc_icon))
		I.color = src.l_sock.color
		src.overlays += I
		if (src.l_sock.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "lfootblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Right Sock
	if (src.r_sock)
		r_sock.screen_loc = ui_rsock
		var/icon/rsoc_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_rsock.dmi' : 'icons/mob/H_M_rsock.dmi', src.r_sock.icon_state)
		var/image/I = image(!lying ? rsoc_icon : flip_icon(rsoc_icon))
		I.color = src.r_sock.color
		src.overlays += I
		if (src.r_sock.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "rfootblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Left Shoe
	if (src.l_shoe)
		l_shoe.screen_loc = ui_lshoe
		var/icon/lsho_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_lshoe.dmi' : 'icons/mob/H_M_lshoe.dmi', src.l_shoe.icon_state)
		src.overlays += image(!lying ? lsho_icon : flip_icon(lsho_icon))
		if (src.l_shoe.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "lfootblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Right Shoe
	if (src.r_shoe)
		r_shoe.screen_loc = ui_rshoe
		var/icon/rsho_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_rshoe.dmi' : 'icons/mob/H_M_rshoe.dmi', src.r_shoe.icon_state)
		src.overlays += image(!lying ? rsho_icon : flip_icon(rsho_icon))
		if (src.r_shoe.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "rfootblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Left Glove
	if (src.l_glove)
		l_glove.screen_loc = ui_lglov
		var/icon/lglo_icon = icon('icons/mob/H_lhand.dmi', src.l_glove.icon_state)
		src.overlays += image(!lying ? lglo_icon : flip_icon(lglo_icon))
		if (src.l_glove.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "lhandblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Right Glove
	if (src.r_glove)
		r_glove.screen_loc = ui_rglov
		var/icon/rglo_icon = icon('icons/mob/H_rhand.dmi', src.r_glove.icon_state)
		src.overlays += image(!lying ? rglo_icon : flip_icon(rglo_icon))
		if (src.r_glove.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "rhandblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

/*horrible*/

	//Trousers
	if (src.trousers && !tucked)
		trousers.screen_loc = ui_bwear
		src.trousers.screen_loc = ui_bwear
		var/icon/trousers_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_bottom.dmi' : 'icons/mob/H_M_bottom.dmi', src.trousers.icon_state)
		var/image/I = image(!lying ? trousers_icon : flip_icon(trousers_icon))
		I.color = src.trousers.color
		src.overlays += I
		if (src.trousers.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "bottomblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Uniform
	if (src.w_uniform)
		w_uniform.screen_loc = ui_twear
		var/iconpath = src.gender == FEMALE ? 'icons/mob/H_F_twear.dmi' : 'icons/mob/H_M_twear.dmi'
		if (iconpath == 'icons/mob/H_F_twear.dmi')
			switch(b_size)
				if("A")	iconpath = 'icons/misc/F_twear_A.dmi'
				if("C")	iconpath = 'icons/misc/F_twear_C.dmi'
				if("D")	iconpath = 'icons/misc/F_twear_D.dmi'
				if("E")	iconpath = 'icons/misc/F_twear_E.dmi'
		src.w_uniform.screen_loc = ui_twear
		var/icon/unif_icon = icon(iconpath, src.w_uniform.icon_state)
		var/image/I = image(!lying ? unif_icon : flip_icon(unif_icon))
		I.color = src.w_uniform.color
		src.overlays += I
		if (src.w_uniform.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "uniformblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

/*horrible*/
	//Trousers
	if (src.trousers && tucked)
		trousers.screen_loc = ui_bwear
		src.trousers.screen_loc = ui_bwear
		var/icon/trousers_icon = icon(src.gender == FEMALE ? 'icons/mob/H_F_bottom.dmi' : 'icons/mob/H_M_bottom.dmi', src.trousers.icon_state)
		var/image/I = image(!lying ? trousers_icon : flip_icon(trousers_icon))
		I.color = src.trousers.color
		src.overlays += I
		if (src.trousers.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "bottomblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Belt
	if (src.belt)
		belt.screen_loc = ui_belt
		var/t1 = src.belt.icon_state
		if(t1 == "brownbelt" && (!tucked || src.gender == FEMALE))	t1 = null
		var/icon/belt_icon = icon('icons/mob/H_belt.dmi', t1)
		src.overlays += image(!lying ? belt_icon : flip_icon(belt_icon))

	//Neck
	if (src.neck)
		neck.screen_loc = ui_neck
		var/icon/neck_icon = icon('icons/mob/H_neck.dmi', src.neck.item_state ? src.neck.item_state :  src.neck.icon_state)
		src.overlays += image(!lying ? neck_icon : flip_icon(neck_icon))

	//Closed Eyes
	if (src.organs["head"] && !(src.mutations & 64) && (closeEye || blinded))
		var/icon/eyes_icon = icon('icons/mob/human_face.dmi', "eyes_closed")
		src.overlays += image(!lying ? eyes_icon : flip_icon(eyes_icon))

	//Ears
	if (src.ears)
		ears.screen_loc = ui_ears
		var/icon/ears_icon = icon('icons/mob/ears.dmi', src.ears.icon_state)
		src.overlays += image(!lying ? ears_icon : flip_icon(ears_icon))

	if (src.wear_suit)
		wear_suit.screen_loc = ui_suit
		var/iconpath = src.gender == FEMALE ? 'icons/mob/H_F_suit.dmi' : 'icons/mob/H_M_suit.dmi'
		if (iconpath == 'icons/mob/H_F_suit.dmi')
			switch(b_size)
				if("A")	iconpath = 'icons/misc/F_suit_A.dmi'
				if("C")	iconpath = 'icons/misc/F_suit_C.dmi'
				if("D")	iconpath = 'icons/misc/F_suit_D.dmi'
				if("E")	iconpath = 'icons/misc/F_suit_E.dmi'

		var/t1 = src.wear_suit.icon_state

		if (t1 == "summertop" && src.wear_suit.tuck && src.trousers)
			t1 = "summertopT"
			src.tucked = 1

		var/icon/suit_icon = icon(iconpath, t1)
		if(src.wear_suit.color)	suit_icon.Blend(src.wear_suit.color, ICON_MULTIPLY)
		var/image/I = image(!lying ? suit_icon : flip_icon(suit_icon))
		src.overlays += I
		if (src.wear_suit.blood_DNA)
			var/A = (istype(src.wear_suit, /obj/item/clothing/suit/apron)) ? "apron" : "suit"
			var/icon/stain_icon = icon(blood_icon_file, "[A]blood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Hair
	if (src.h_style && src.organs["head"] && !(src.mutations & 64) && \
	! ( istype(src.head,/obj/item/clothing/head/hood) || istype(src.wear_mask,/obj/item/clothing/mask/noh/ski) ) )
		var/icon/hair_overlay = icon('icons/mob/human_face.dmi', h_style)
		hair_overlay.Blend(src.h_color, ICON_ADD)
		src.overlays += image(!lying ? hair_overlay : flip_icon(hair_overlay))

	//Glasses
	if (src.glasses)
		glasses.screen_loc = ui_glasses
		var/icon/eyes_icon = icon('icons/mob/H_eyes.dmi', src.glasses.icon_state)
		src.overlays += image(!lying ? eyes_icon : flip_icon(eyes_icon))

	//Mask
	if (src.wear_mask)
		wear_mask.screen_loc = ui_mask
		var/icon/mask_icon = icon('icons/mob/H_mask.dmi', src.wear_mask.icon_state)
		var/image/I = image(!lying ? mask_icon : flip_icon(mask_icon))
		I.color = src.wear_mask.color
		src.overlays += I

		if (src.wear_mask.blood_DNA && !istype(src.wear_mask, /obj/item/clothing/mask/cigarette))
			var/icon/stain_icon = icon(blood_icon_file, "maskblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))

	//Head
	if (src.head)
		head.screen_loc = ui_head
		var/t1 = src.head.icon_state
		if(src.h_style == "Dakutei" && t1 == "towel")	t1 = "towelD"
		var/icon/head_icon = icon('icons/mob/head.dmi', t1)
		var/image/I = image(!lying ? head_icon : flip_icon(head_icon))
		I.color = src.head.color
		src.overlays += I
		if (src.head.blood_DNA)
			var/icon/stain_icon = icon(blood_icon_file, "helmetblood")
			src.overlays += image(!lying ? stain_icon : flip_icon(stain_icon))


	if (src.mutations & 64 || src.hiding_identity() || !src.organs["head"])
		src.name = "Unknown"
	else
		src.name = src.real_name

	if (src.phone)		src.phone.screen_loc = ui_id
	if (src.wallet)		src.wallet.screen_loc  = ui_wallet

	if (src.back)
		back.screen_loc = ui_back
		var/icon/back_icon = icon('icons/mob/back.dmi', src.back.icon_state)
		src.overlays += image(!lying ? back_icon : flip_icon(back_icon))

	if (src.handcuffed)
		src.pulling = null
		var/H = "handcuff"
		if(src.handcuffed.icon_state == "tape")	H = "taped"
		var/icon/cuff_icon = icon('icons/mob/mob.dmi', H)
		src.overlays += image(!lying ? cuff_icon : flip_icon(cuff_icon))

	if (src.p_blade)
		var/icon/pbla_icon = icon('icons/mob/mob.dmi', "blade[p_blade.hand][(src.gender == FEMALE) ? "M" : "F"]")
		src.overlays += image(!lying ? pbla_icon : flip_icon(pbla_icon))

	if (disguised_as_kumakuro())
		src.overlays.Cut()
		src.name = "Kumakuro"

	if (src.client)
		src.client.screen -= src.contents
		src.client.screen += src.contents

	if (src.r_hand)
		var/t1 = src.r_hand.item_state ? src.r_hand.item_state : src.r_hand.icon_state
		if(istype(src.r_hand, /obj/item/weapon/twohanded))
			var/obj/item/weapon/twohanded/TH = src.r_hand
			if(TH.change_icon_state && TH.wielded)	t1 = TH.change_icon_state
		if(src.r_hand.blood_DNA && t1 in bloody_inhands)
			t1 += "b"
			if(blood_icon_file == 'icons/effects/blood_pink.dmi')	t1 += "p"
		var/image/I = image("icon" = 'icons/mob/items_righthand.dmi', "icon_state" = t1)
		if(src.r_hand.color)	I.color = src.r_hand.color
		src.overlays += I

		src.r_hand.screen_loc = ui_rhand

	if (src.l_hand)
		var/t1 = src.l_hand.item_state ? src.l_hand.item_state : src.l_hand.icon_state
		if(istype(src.l_hand, /obj/item/weapon/twohanded))
			var/obj/item/weapon/twohanded/TH = src.l_hand
			if(TH.change_icon_state && TH.wielded)	t1 = TH.change_icon_state
		if(src.l_hand.blood_DNA && t1 in bloody_inhands)
			t1 += "b"
			if(blood_icon_file == 'icons/effects/blood_pink.dmi')	t1 += "p"
		var/image/I = image("icon" = 'icons/mob/items_lefthand.dmi', "icon_state" = t1)
		if(src.l_hand.color)	I.color = src.l_hand.color
		src.overlays += I

		src.l_hand.screen_loc = ui_lhand

	if(src.wet_overlay)
		src.update_wet_overlay()
		src.overlays += wet_overlay

	if(src.mood_sprite)
		var/icon/mood_icon = icon('icons/mob/talk.dmi', mood_sprite)
		src.overlays += image(!lying ? mood_icon : flip_icon(mood_icon))

	if(invisibility != INVISIBILITY_INVIS)	invisibility = 0

/mob/living/carbon/human/attack_hand(mob/living/carbon/human/M as mob)
	if (!ticker)	return

	if (ticker && ticker.round_special == "Suicide Club" && real_name == ticker.RS_mod && M.mind && M.mind.assigned_role == "Suicide Club")
		M << "[SMAG]<B><I>No! I've made an oath to never touch this disgusting creature!</I></B>[_S]"
		return

	if (ishuman(M) && istype(src.neck,/obj/item/clothing/neck/ctrl_collar) && istype(M.wear_suit,/obj/item/clothing/suit/teksuit))
		M.friendly_approach(src)
		playsound(src.loc, 'sound/jbsounds/mood_happy.ogg', 25)
		M.visible_message("[SGRN][chaticon(M)] removes [chaticon(src)]'s [chaticon(src.neck)].[_S]")
		src.drop_from_slot(src.neck)
		return

	if (M.a_intent == "help" || (src.disguised_as_kumakuro() && M.a_intent != "hurt") )
		if (src.health > -25)
			M.friendly_approach(src)
			if (src.resting || src.sleeping || src.paralysis || src.stunned || src.weakened)
				if (src.resting)		src.resting = 0
				if (src.sleeping >= 2) src.sleeping -=2
				if (src.paralysis >= 3) src.paralysis -= 3
				if (src.stunned >= 3) src.stunned -= 3
				if (src.weakened >= 3) src.weakened -= 3
				if (src.oxyloss >= 2)	src.oxyloss-=2
				playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
				src.visible_message("[SBLU][chaticon(M)] shakes [chaticon(src)]![_S]")
				weak_shake(src)
			else
				if (M == src && M.zone_sel.selecting == "groin")
					if (M.last_special <= world.time && !M.is_covered("groin"))
						if(M.gender == MALE && M.h_scene_meter <= -10)
							M << "[SMAG]I can't get it up yet![_S]"
							return
						M.visible_message("[SSEX][chaticon(M)] [pick("fondles","touches","plays with")] [himself(M)]![_S]")
						M.last_special = world.time + 6
						M.h_scene_meter += pick(0,3)
						if(M.pain)	flick("love",M.pain)
						playsound(M.loc, "fuck", 75)
						if (M.gender == FEMALE && prob(10+M.h_scene_meter/3))	M.emote("moan")
						if (M.h_scene_meter >= 50)	M.h_scene_finish()
				else
					var/verbb = "hugs"
					switch(M.zone_sel.selecting)
						if("l_hand","r_hand")	verbb = "holds hands with"
						if("head")				verbb = "pets"
					src.visible_message("[SSEX][chaticon(M)] [verbb] [chaticon(src)]![_S]")
					playsound(src.loc, 'sound/jbsounds/mood_happy.ogg', 25)
		else
			if (src.stat == 1)
				if (istype(M.head,/obj/item/clothing/head/hood) || istype(src.head,/obj/item/clothing/head/hood) || \
				istype(M.wear_mask,/obj/item/clothing/mask/noh) || istype(src.wear_mask,/obj/item/clothing/mask/noh) || \
				istype(M.wear_mask,/obj/item/weapon/handcuffs/tape))
					M << "[SMAG]<I>Remove that mask!</I>[_S]"
					return
				M.friendly_approach(src)
				if(!do_mob(M, src, 70))	return
				var/suff = min(src.oxyloss, rand(2,6))
				src.oxyloss -= suff
				src.updatehealth()
				src.visible_message("[SBLU][chaticon(M)] performs CPR on [chaticon(src)]![_S]")
			else if (src.stat == 2)	M << "<FONT COLOR=maroon>[chaticon(src)] is unresponsive.</FONT>"
	else
		if (M.a_intent == "grab")
			if (M == src)
				var/Z = M.zone_sel.selecting
				if (Z in list("eyes", "mouth"))	Z = "head"
				var/datum/organ/external/E = (src.organs[Z] && istype(src.organs[Z],/datum/organ/external)) ? src.organs[Z] : null
				if(E)
					var/N = parse_zone(E.name)
					if(E.bandages)
						E.bandages = 0
						M.visible_message("[SBLU][chaticon(M)] tears the bandages off [his(M)] [N].[_S]")
						playsound(M.loc, 'sound/jbsounds/bandage.ogg', 60)

						var/obj/item/I = new/obj/item/weapon/bandages(M.loc)
						I.name = "ripped bandage"
						I.icon_state = "bandage"
						I.desc = "Dressing of scarred glory."
						if(E.bleeding)	I.add_blood(M)
					else
						if(M.gender == FEMALE && N == "chest")	N = pick("breasts","breasties","chest")
						M.visible_message("[SBLU][chaticon(M)] squeezes [his(M)] [N].[_S]")
				return
			M.approach_animation(src)
			if(M.client)	M.client.approach(x < M.x, y > M.y)
			var/obj/item/weapon/grab/G = new /obj/item/weapon/grab( M )
			G.assailant = M
			if (M.hand)	M.l_hand = G
			else		M.r_hand = G
			G.layer = 20
			G.affecting = src
			src.grabbed_by += G
			G.synch()
			playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
			src.visible_message("[SRED][chaticon(M)] has grabbed [chaticon(src)] forcefully![_S]")
			M.next_move = world.time + GRAB_DELAY
		else
			if (M.a_intent == "hurt")
				var/damage = rand(1, floor(M.get_stat("POW")/1.4)) + (M.fix_dir ? rand(1,2) : 0)
				damage = max(rand(2,3),damage - ceil(src.get_stat("HT")/rand(2,8)))
				var/datum/organ/external/affecting = src.organs["chest"]
				var/t = M.zone_sel.selecting
				if ((t in list( "eyes", "mouth" )))	t = "head"
				var/def_zone = ran_zone(t)
				if (src.organs[def_zone])	affecting = src.organs[def_zone]

				if (M.mind && M.mind.special_role == "Dead Apostle")
					if(M == src)	return
					if(M.wear_mask && !istype(M.wear_mask,/obj/item/clothing/mask/blood))
						M << "[SRED]Take your <I><B>[M.wear_mask]</B></I> off first.[_S]"
						return
					if(t == "head")
						if(src.blood_liters <= 0)
							M << "[SMAG]<I>I've sucked enough blood from [chaticon(src)]</I>.[_S]"
							return
						src.visible_message("[SRED][chaticon(M)] begins sinking [his(M)] fangs into [chaticon(src)]'s throat![_S]")
						playsound(M.loc, 'sound/jbsounds/vampire_fangs.ogg', 70)
						if(!do_mob(M, src, 20))	return
						playsound(M.loc, 'sound/jbsounds/vampire_bite.ogg', 70)
						src.visible_message("[SRED][chaticon(M)]'s siphons the blood from [chaticon(src)]'s throat![_S]")
						src.blood_liters = max(0,src.blood_liters-1)
						src.oxyloss += rand(18,32)
						M.culprit_points += 2
						M.equip_if_possible(new /obj/item/clothing/mask/blood(M), slot_wear_mask)
					else
						src.visible_message("[SRED]<B>[chaticon(M)] [M] bites [chaticon(src)]!</B>[_S]")
						M.approach_animation(src)
						affecting.take_damage(damage+5,light=1)
						playsound(M.loc, 'sound/jbsounds/vampire_bite.ogg', 70)

					/////////////////////////
					M.lastattacked = src
					src.lastattacker = M
					/////////////////////////

					src.UpdateDamageIcon()
					src.updatehealth()
				else if (M.mind && M.mind.special_role == "Ghoul")
					if (M == src)	return
					src.visible_message("[SRED]<B>[chaticon(M)] [pick("claws at","attacks","swings at")] [chaticon(src)]!</B>[_S]")
					M.approach_animation(src)
					affecting.take_damage(damage,light=1)
					playsound(M.loc, pick('sound/jbsounds/vampire_ghoulatk1.ogg','sound/jbsounds/vampire_ghoulatk2.ogg',\
					'sound/jbsounds/vampire_ghoulatk3.ogg'), 70)

					if (src.stat == 2 && src.mind && !src.mind.special_role)
						if(src.ghost)	src.ghost.reenter_corpse()

						if(src.client)
							src.revive()
							src.stunned += 3
							src.mind.special_role = "Ghoul"
							src.a_intent = "hurt"
							src.hud_used.action_intent.icon_state = "harm"
							src.mind.tag = M.mind.tag
							flick("flash",src.flash)
							src << sound('sound/jbsounds/vampire_ghoul.ogg',volume=65)
							src << "<BR><CENTER><B><FONT COLOR=maroon>You are a GHOUL.</B><BR>\
The Dead Apostle [src.mind.tag]now holds complete control over your miserable existence. In this new wretched form, you obey all their \
commands and crush anyone who could compromise their safety, even if it means you'll get crushed as well.</FONT><BR></CENTER><BR>"

					if (prob(damage*2))	affecting.bleed(rand(2,5))

					/////////////////////////
					M.lastattacked = src
					src.lastattacker = M
					/////////////////////////

					src.UpdateDamageIcon()
					src.updatehealth()

				else if ((istype(affecting, /datum/organ/external) && prob(rand(75,80)+M.get_stat("HEC"))))
					if (M.mutations & 8)
						damage += 5
						spawn(0)
							src.paralysis += 1
							step_away(src,M,15)
							sleep(3)
							step_away(src,M,15)
					playsound(src.loc, "punch", 25)
					src.visible_message("[SRED]<B>[chaticon(M)] has punched [chaticon(src)]!</B>[_S]")
					M.approach_animation(src)
					if(M.client)	M.client.approach(x < M.x, y > M.y)
					affecting.take_damage(damage,light=(damage<10))

					if (def_zone == "head")
						if (damage >= 5 && prob(damage+(M.get_stat("POW")*0.5)))
							if (src.weakened < 5)	src.Weaken(rand(3, 5))
							playsound(src.loc, "slam", 50)
							src.visible_message("[SRED]<B>[M] has weakened [src]!</B>[_S]","[SRED]You hear someone fall.[_S]")
					else if (def_zone == "chest")
						if (damage >= 5 && prob(damage+(M.get_stat("POW")*0.5)))
							if (src.weakened < 5)	src.Weaken(5)
							playsound(src.loc, "slam", 50)
							src.visible_message("[SRED]<B>[M] has knocked down [src]!</B>[_S]","[SRED]You hear someone fall.[_S]")
							if(src.stat != 2)	src.stat = 1
					else if (def_zone == "groin")
						if (damage >= 5 && prob(damage+(M.get_stat("POW")*0.5)))
							if (src.weakened < 3)	src.Weaken(3)
							playsound(src.loc, "slam", 50)
							src.visible_message("[SRED]<B>[M] has knocked down [src]!</B>[_S]","[SRED]You hear someone fall.[_S]")
							if(src.stat != 2)	src.stat = 1

					/////////////////////////
					M.lastattacked = src
					src.lastattacker = M
					/////////////////////////

					src.UpdateDamageIcon()
					src.updatehealth()

					if(damage && src.disguised_as_kumakuro())
						M.lastattacker = src
						M.collar_beep()
				else
					playsound(src.loc, 'sound/weapons/punchmiss.ogg', 25, 1, -1)
					src.visible_message("[SRED]<B>[chaticon(M)] has attempted to punch [chaticon(src)]!</B>[_S]")
					return
			else
				var/rand1 = ceil(rand(1, M.get_stat("HEC"))   * (rand(100,150) / 100))
				var/rand2 = ceil(rand(1, src.get_stat("HEC")) * (rand(100,150) / 100))
				if (!lying)
					var/t = M.zone_sel.selecting
					switch(t)
						if("r_leg")	t = "r_foot"
						if("l_leg")	t = "l_foot"
						if("r_arm")	t = "r_hand"
						if("l_arm")	t = "l_hand"
						if("groin")	t = "chest"
						if("mouth","eyes")	t = "head"
					if		(istype(src.l_hand,/obj/item/weapon/basketball))	t = "l_hand"
					else if (istype(src.r_hand,/obj/item/weapon/basketball))	t = "r_hand"
					if (src == M && t != "head")	return
					for(var/obj/item/weapon/grab/G in M.grabbed_by)	if(G.assailant == src && G.affecting == M)	rand1 /= rand(3,5)

					switch(t)
						if("head")
							src.visible_message("[SRED][chaticon(M)] slaps [chaticon(src)] in the face![_S]")
							playsound(src.loc, 'sound/jbsounds/H/spank1.ogg', 70, 1)
							M.friendly_approach(src)
							if(M.client)	M.client.shake(1)
							weak_shake(src)
						if("chest")
							M.approach_animation(src)
							if(M.client)	M.client.approach(x < M.x, y > M.y)
							if (rand1 > rand2)
								var/D = get_dir(M, src)
								if(!D)	D = M.dir
								var/turf/T = get_step(src, D)
								src.visible_message("[SRED][chaticon(M)] shoves [chaticon(src)]![_S]")
								playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1)
								src.throw_at(T, 1, 1)
							else
								playsound(src.loc, 'sound/weapons/punchmiss.ogg', 35, 1)
								src.visible_message("[SRED][chaticon(M)] has attempted to shove [chaticon(src)]![_S]")
						if("l_hand","r_hand")
							M.approach_animation(src)
							if(M.client)	M.client.approach(x < M.x, y > M.y)
							if (floor(rand1*1.25) > rand2)
								var/swap_hands = ( (other_equipped() && !equipped()) ) ? 1 : 0
								if (!swap_hands && (l_hand && r_hand && ((t == "l_hand" && !hand) || (t == "r_hand" && hand)))) swap_hands = 1
								var/obj/item/I = !swap_hands ? src.equipped() : src.other_equipped()
								src.drop_item(active=!swap_hands)
								playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1)
								src.visible_message("[SRED][chaticon(M)] has disarmed [chaticon(src)]![_S]")
								if(I && (istype(I,/obj/item/weapon/basketball) || M.get_stat("HEC") >= rand(14,16) || \
								prob(rand1))) I.attack_hand(M)
							else
								playsound(src.loc, 'sound/weapons/punchmiss.ogg', 35, 1)
								src.visible_message("[SRED][chaticon(M)] has attempted to disarm [chaticon(src)]![_S]")
								var/obj/item/C = locate(/obj/item/weapon/twohanded/chainsaw) in src
								if(C && C.force)
									var/datum/organ/external/affecting = M.organs[pick("l_hand", "r_hand")]
									affecting.take_damage(rand(25,75), 0)
									M.UpdateDamageIcon()
									M.updatehealth()
									M.visible_message("[SRED]<I>[M] cuts his hand on [chaticon(C)]!</I>[_S]")
						if("l_foot","r_foot")
							M.approach_animation(src)
							if(M.client)	M.client.approach(x < M.x, y > M.y)
							if (floor(rand1*0.75) > rand2)
								playsound(src.loc, "slam", 50)
								src.visible_message("[SRED][chaticon(M)] trips [chaticon(src)]![_S]")
								src.Weaken(rand(4,8))
								shake_animation(src)
							else
								playsound(src.loc, 'sound/weapons/punchmiss.ogg', 35, 1)
								src.visible_message("[SRED][chaticon(M)] has attempted to trip [chaticon(src)]![_S]")
				else
					if (rand1+rand(3,4) >= rand2)
						var/damage = rand(6, M.get_stat("POW")-rand(2,3)) //can be stronger than punches

						var/datum/organ/external/affecting = src.organs["chest"]
						var/t = M.zone_sel.selecting
						if (t in list( "eyes", "mouth" ))	t = "head"
						var/def_zone = ran_zone(t)
						if (src.organs[def_zone])	affecting = src.organs[def_zone]

						M.approach_animation(src)
						if(M.client)	M.client.approach(x < M.x, y > M.y)
						playsound(src.loc, "punch", 25)
						src.visible_message("[SRED]<B>[chaticon(M)] has kicked [chaticon(src)] in the [parse_zone(affecting.name)]!</B>[_S]")
						affecting.take_damage(damage,light=1)
						UpdateDamageIcon()
						updatehealth()
						weakened  += rand(1,floor(M.get_stat("POW")/5)) //2-5
						if(weakened >= 6) Weaken(5)
						if(prob(bruteloss/3))
							if (M.hands.dir == SOUTH) //left foot
								if (M.l_shoe)		M.l_shoe.add_blood(src)
								else if(M.l_sock)	M.l_sock.add_blood(src)
								else				M.equip_if_possible(new /obj/item/clothing/shoes/blood(M), slot_l_shoe)
							else if (M.hands.dir == NORTH) //right foot
								if (M.r_shoe)		M.r_shoe.add_blood(src)
								else if(M.r_sock)	M.r_sock.add_blood(src)
								else				M.equip_if_possible(new /obj/item/clothing/shoes/blood(M), slot_r_shoe)
					else
						playsound(src.loc, 'sound/weapons/punchmiss.ogg', 25, 1, -1)
						M.friendly_approach(src)
						src.visible_message("[SRED]<I>[chaticon(M)] tries to kick [chaticon(src)], but misses!</I>[_S]")

	return

/mob/living/carbon/human/restrained()
	if (src.handcuffed)	return 1
	return 0

/mob/living/carbon/human/proc/update_body()
	if(src.stand_icon)	del(src.stand_icon)
	if(src.lying_icon)	del(src.lying_icon)

	var/g = "m"
	if (src.gender == MALE)			g = "m"
	else if (src.gender == FEMALE)	g = "f"

	src.stand_icon = new /icon('icons/mob/human.dmi', "blank")
	src.lying_icon = new /icon('icons/mob/human.dmi', "blank")

	if (src.mutations & 64)
		src.stand_icon.Blend(new /icon('icons/mob/mob.dmi', "husk"), ICON_OVERLAY)
		src.lying_icon.Blend(flip_icon(new /icon('icons/mob/mob.dmi', "husk")), ICON_OVERLAY)
		return
	else if (src.disguised_as_kumakuro())
		src.stand_icon.Blend(new /icon('icons/obj/JB_objs.dmi', "kumakuro"), ICON_OVERLAY)
		src.lying_icon.Blend(flip_icon(new /icon('icons/obj/JB_objs.dmi', "kumakuro")), ICON_OVERLAY)
		return
	else if ( istype(src,/mob/living/carbon/human/lordjb) )
		src.stand_icon.Blend(new /icon('icons/mob/mob.dmi', "Lord JB"), ICON_OVERLAY)
		src.lying_icon.Blend(flip_icon(new /icon('icons/mob/mob.dmi', "Lord JB")), ICON_OVERLAY)
		return
	else
		src.stand_icon.Blend(new /icon('icons/mob/human.dmi', "chest_[g]"), ICON_OVERLAY)
		src.lying_icon.Blend(flip_icon(new /icon('icons/mob/human.dmi', "chest_[g]")), ICON_OVERLAY)

		for (var/part in list("head", "l_arm", "r_arm", "l_leg", "r_leg", "l_foot", "r_foot", "groin")) /*JB*/
			if(organs[part])
				src.stand_icon.Blend(new /icon('icons/mob/human.dmi', "[part]_[g]"), ICON_OVERLAY)
				src.lying_icon.Blend(flip_icon(new /icon('icons/mob/human.dmi', "[part]_[g]")), ICON_OVERLAY)

				if(part == "groin" && gender == FEMALE)
					var/icon/SI = new /icon('icons/mob/mob.dmi', "bush")
					SI.Blend(src.h_color, ICON_ADD)
					src.stand_icon.Blend(SI, ICON_OVERLAY)
					src.lying_icon.Blend(flip_icon(new /icon(SI)), ICON_OVERLAY)

		for (var/part in list("l_hand", "r_hand"))
			if(organs[part])
				src.stand_icon.Blend(new /icon('icons/mob/human.dmi', part), ICON_OVERLAY)
				src.lying_icon.Blend(flip_icon(new /icon('icons/mob/human.dmi', part)), ICON_OVERLAY)

	// Skin tone
	if (src.s_tone >= 0)
		src.stand_icon.Blend(rgb(src.s_tone, src.s_tone, src.s_tone), ICON_ADD)
		src.lying_icon.Blend(rgb(src.s_tone, src.s_tone, src.s_tone), ICON_ADD)
	else
		src.stand_icon.Blend(rgb(-src.s_tone,  -src.s_tone,  -src.s_tone), ICON_SUBTRACT)
		src.lying_icon.Blend(rgb(-src.s_tone,  -src.s_tone,  -src.s_tone), ICON_SUBTRACT)

	if (src.organs["head"] && !(src.mutations & 64) && !(src.disguised_as_kumakuro()))
		var/E = (src.mind && src.mind.special_role == "Parasite Hunter" && src.mutations & 32) ? "hunt" : "eyes"
		var/icon/eyes_icon = new/icon('icons/mob/human_face.dmi', E)
		eyes_icon.Blend(e_color, ICON_ADD)

		src.stand_icon.Blend(eyes_icon, ICON_OVERLAY)
		src.lying_icon.Blend(flip_icon(eyes_icon), ICON_OVERLAY)

/obj/equip_e/human/process()
	var/marked_for_removal = 0
	if (source && target && source.machine == target)	target.show_inv(source)
	if (!src.item)
		switch(src.place)
			if("head")
				if (!target.head || (target.head && !target.head.removable))	marked_for_removal = 1
			if("mask")
				if (!target.wear_mask || (target.wear_mask && !target.wear_mask.removable))	marked_for_removal = 1
			if("l_hand")
				if (!target.l_hand || (target.l_hand && !target.l_hand.removable))	marked_for_removal = 1
			if("r_hand")
				if (!target.r_hand || (target.r_hand && !target.r_hand.removable))	marked_for_removal = 1
			if("suit")
				if (!target.wear_suit || (target.wear_suit && !target.wear_suit.removable))	marked_for_removal = 1
			if("trousers")
				if (!target.trousers || (target.trousers && !target.trousers.removable))	marked_for_removal = 1
			if("r_shoe")
				if (!target.r_shoe || (target.r_shoe && !target.r_shoe.removable))	marked_for_removal = 1
			if("l_shoe")
				if (!target.l_shoe || (target.l_shoe && !target.l_shoe.removable))	marked_for_removal = 1
			if("r_sock")
				if (!target.r_sock || target.r_shoe || (target.r_sock && !target.r_sock.removable))
					marked_for_removal = 1
					if(src.target.r_shoe) src.source << "[SMAG]The [chaticon(target.r_shoe,1)] is in the way.[_S]"
			if("l_sock")
				if (!target.l_sock || target.l_shoe || (target.l_sock && !target.l_sock.removable))
					marked_for_removal = 1
					if(target.l_shoe) source << "[SMAG]The [chaticon(target.l_shoe,1)] is in the way.[_S]"
			if("r_glove")
				if (!target.r_glove || (target.r_glove && !target.r_glove.removable))	marked_for_removal = 1
			if("l_glove")
				if (!target.l_glove || (target.l_glove && !target.l_glove.removable))	marked_for_removal = 1
			if("neckwear")
				if (!target.neck || (target.neck && !target.neck.removable))	marked_for_removal = 1
			if("wallet")
				if (!target.wallet)	marked_for_removal = 1
			if("underwear")
				if (!target.uwear || (target.trousers && !istype(target.trousers, /obj/item/clothing/bottom/skirt)) )
					marked_for_removal = 1
					if(target.trousers && !istype(target.trousers, /obj/item/clothing/bottom/skirt))
						source << "[SMAG]The [chaticon(target.trousers,1)] is in the way.[_S]"
			if("uniform")
				if (!target.w_uniform || target.wear_suit || (target.w_uniform && !target.w_uniform.removable))
					marked_for_removal = 1
					if(target.wear_suit) source << "[SMAG]The [chaticon(target.wear_suit,1)] is in the way.[_S]"
			if("back")
				if (!target.back)	marked_for_removal = 1
			if("handcuff")
				if (!src.target.handcuffed)	marked_for_removal = 1
			if("phone")
				if (!src.target.phone || !src.target.w_uniform)	marked_for_removal = 1
		if(marked_for_removal)
			del(src)
			return
	if (src.item)
		var/object
		switch(src.place)
			if("mask")		object = target.wear_mask
			if("l_hand")	object = target.l_hand
			if("r_hand")	object = target.r_hand
			if("suit")		object = target.wear_suit
			if("trousers")	object = target.trousers
			if("r_shoe")	object = target.r_shoe
			if("l_shoe")	object = target.l_shoe
			if("r_sock")	object = target.r_sock
			if("l_sock")	object = target.l_sock
			if("r_glove")	object = target.r_glove
			if("l_glove")	object = target.l_glove
			if("neckwear")	object = target.neck
			if("wallet")	object = target.wallet
			if("underwear")	object = target.uwear
			if("uniform")	object = target.w_uniform
			if("back")		object = target.back
			if("handcuff", "pockets")	marked_for_removal = 1
		if(istype(object,/obj/item))	marked_for_removal = 1
		if(isgrab(item))				marked_for_removal = 1
		if(marked_for_removal)
			del(src)
			return
		target.visible_message("[SGRN][chaticon(source)] is trying to put \icon[item] [item] on [chaticon(target)].[_S]")
	else
		var/message = null
		var/S = "[chaticon(source)]"
		var/I = " is trying to take off "
		var/T = "[chaticon(target)]"
		switch(src.place)
			if("mask")		message = "[S][I]\icon[target.wear_mask] <B>[target.wear_mask]</B> from [T]'s head!"
			if("l_hand")	message = "[S][I]\icon[target.l_hand] <B>[target.l_hand]</B> from [T]'s left hand!"
			if("r_hand")	message = "[S][I]\icon[target.r_hand] <B>[target.r_hand]</B> from [T]'s right hand!"
			if("eyes")		message = "[S][I]\icon[target.glasses] <B>[target.glasses]</B> from [T]'s eyes!"
			if("ears")		message = "[S][I]\icon[target.ears] <B>[target.ears]</B> from [T]'s ears!"
			if("head")		message = "[S][I]\icon[target.head] <B>[target.head]</B> from [T]'s head!"
			if("belt")		message = "[S][I]\icon[target.belt] <B>[target.belt]</B> from [T]'s belt!"
			if("suit")		message = "[S][I]\icon[target.wear_suit] <B>[target.wear_suit]</B> from [T]'s body!"
			if("trousers")	message = "[S][I]\icon[target.trousers] <B>[target.trousers]</B> from [T]'s legs!"
			if("r_shoe")	message = "[S][I]\icon[target.r_shoe] <B>[target.r_shoe]</B> from [T]'s right foot!"
			if("l_shoe")	message = "[S][I]\icon[target.l_shoe] <B>[target.l_shoe]</B> from [T]'s left foot!"
			if("r_sock")	message = "[S][I]\icon[target.r_sock] <B>[target.r_sock]</B> from [T]'s right foot!"
			if("l_sock")	message = "[S][I]\icon[target.l_sock] <B>[target.l_sock]</B> from [T]'s left foot!"
			if("r_glove")	message = "[S][I]\icon[target.r_glove] <B>[target.r_glove]</B> from [T]'s right hand!"
			if("l_glove")	message = "[S][I]\icon[target.l_glove] <B>[target.l_glove]</B> from [T]'s left hand!"
			if("neckwear")	message = "[S][I]\icon[target.neck] <B>[target.neck]</B> from around [T]'s neck!"
			if("underwear")	message = "[S][I][T]'s underwear!"
			if("wallet")	message = "[S][I][T]'s wallet!"
			if("back")		message = "[S][I]\icon[target.back] <B>[target.back]</B> from [T]'s back!"
			if("handcuff")	message = "[S] is trying to unhandcuff [T]!"
			if("uniform")	message = "[S][I]\icon[target.w_uniform] <B>[target.w_uniform]</B> from [T]'s back!"
			if("pockets")	message = "[S] is trying to empty [T]'s pockets!!"
			if("phone")		message = "[S] is trying to take off [target.phone] from [T]'s uniform!"
		target.visible_message("[SRED][message][_S]")
	if(!do_mob(source, target, 40))	return
	src.done()
	return

/obj/equip_e/human/proc/target_equip(var/slot = "")
	if(src.source && src.target && src.item && istype(src.item,/obj/item))
		src.source.drop_item()
		if(!src)	return
		src.loc = src.target
		src.item.loc = src.target
		src.item.layer = 20
		switch(slot)
			if("phone")		src.target.phone = src.item
			if("head")		src.target.head = src.item
			if("mask")		src.target.wear_mask = src.item
			if("eyes")		src.target.glasses = src.item
			if("belt")		src.target.belt = src.item
			if("back")		src.target.back = src.item
			if("ears")		src.target.ears = src.item
			if("suit")		src.target.wear_suit = src.item
			if("uniform")	src.target.w_uniform = src.item
			if("trousers")	src.target.trousers = src.item
			if("l_hand")	src.target.l_hand = src.item
			if("r_hand")	src.target.r_hand = src.item
			if("l_shoe")	src.target.l_shoe = src.item
			if("r_shoe")	src.target.r_shoe = src.item
			if("l_sock")	src.target.l_sock = src.item
			if("r_sock")	src.target.r_sock = src.item
			if("l_glove")	src.target.l_glove = src.item
			if("r_glove")	src.target.r_glove = src.item
			if("neckwear")	src.target.neck = src.item
			if("underwear")	src.target.uwear = src.item
			if("wallet")	src.target.wallet = src.item

/obj/equip_e/human/done()
	if(!src.source || !src.target || !src)		return
	if(LinkBlocked(src.s_loc,src.t_loc) || src.source.restrained() || isnull(src.place))	return
	switch(src.place)
		if("mask")
			if (src.target.wear_mask)	src.target.drop_from_slot(src.target.wear_mask, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_FACE)	target_equip(place)
		if("eyes")
			if (src.target.glasses)		src.target.drop_from_slot(src.target.glasses, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_EYES)	target_equip(place)
		if("belt")
			if (src.target.belt)		src.target.drop_from_slot(src.target.belt, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_BELT && src.target.w_uniform)	target_equip(place)
		if("head")
			if (src.target.head)		src.target.drop_from_slot(src.target.head, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_HEAD)	target_equip(place)
		if("ears")
			if (src.target.ears)		src.target.drop_from_slot(src.target.ears, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_EARS)	target_equip(place)
		if("l_hand")
			if (src.target.l_hand)		src.target.drop_from_slot(src.target.l_hand, 1)
			else if (istype(src.item, /obj/item))		target_equip(place)
		if("r_hand")
			if (src.target.r_hand)		src.target.drop_from_slot(src.target.r_hand, 1)
			else if (istype(src.item, /obj/item))	target_equip(place)
		if("uniform")
			if (src.target.w_uniform)	src.target.drop_from_slot(src.target.w_uniform, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_UNIFORM)	target_equip(place)
		if("suit")
			if (src.target.wear_suit)	src.target.drop_from_slot(src.target.wear_suit, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_OCLOTHING)	target_equip(place)
		if("trousers")
			if (src.target.trousers)
				var/obj/item/W = src.target.trousers
				src.target.drop_from_slot(W, 1)
				W = src.target.phone
				if (W)	src.target.drop_from_slot(W, 1)
				W = src.target.wallet
				if (W)	src.target.drop_from_slot(W, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_TROUSERS)	target_equip(place)
		if("r_shoe")
			if (src.target.r_shoe)		src.target.drop_from_slot(src.target.r_shoe, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_SHOE)	target_equip(place)
		if("l_shoe")
			if (src.target.l_shoe)		src.target.drop_from_slot(src.target.l_shoe, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_SHOE)	target_equip(place)
		if("r_sock")
			if (src.target.r_sock)		src.target.drop_from_slot(src.target.r_sock, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_SOCK)	target_equip(place)
		if("l_sock")
			if (src.target.l_sock)		src.target.drop_from_slot(src.target.l_sock, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_SOCK)	target_equip(place)
		if("r_glove")
			if (src.target.r_glove)		src.target.drop_from_slot(src.target.r_glove, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_HAND)	target_equip(place)
		if("l_glove")
			if (src.target.l_glove)		src.target.drop_from_slot(src.target.l_glove, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_HAND)	target_equip(place)
		if("neckwear")
			if (src.target.neck)		src.target.drop_from_slot(src.target.neck, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_NECK)	target_equip(place)
		if("wallet")
			if (src.target.wallet)		src.target.drop_from_slot(src.target.wallet, 1)
			else if (istype(src.item, /obj/item/weapon/storage/wallet))	target_equip(place)
		if("underwear")
			if (src.target.uwear)		src.target.drop_from_slot(src.target.uwear, 1)
			else if (src && src.item && src.item.slot_flags & SLOT_UNDY)	target_equip(place)
		if("phone")
			if (src.target.phone)	src.target.drop_from_slot(src.target.phone, 1)
			else if (istype(src.item, /obj/item/weapon/card) && src.target.w_uniform)	target_equip(place)
		if("back")
			if (src.target.back)	src.target.drop_from_slot(src.target.back, 1)
			else if (src && src.item && (src.item.flags & 1) && istype(src.item, /obj/item))	target_equip(place)
		if("handcuff")
			if (src.target.handcuffed)	src.target.drop_from_slot(src.target.handcuffed, 1)
		if("pockets")
			if (src.target.trousers)
				var/list/L = list(src.target.phone, src.target.wallet)
				if(src.target.trousers.l_pock)	L += src.target.trousers.l_pock.contents
				if(src.target.trousers.r_pock)	L += src.target.trousers.r_pock.contents
				for(var/obj/item/I in L)
					if(istype(I.loc, /obj/item/weapon/storage/pocket))	I.loc = src.target
					src.target.drop_from_slot(I, 1)
	if(src.source)	src.source.update_clothing()
	if(src.target)	src.target.update_clothing()
	if(source && target && source.machine == target)	target.show_inv(source)
	del(src)
	return

/mob/living/carbon/human/proc/TakeDamage(zone, brute, burn)
	var/datum/organ/external/E = src.organs[zone]
	if (istype(E, /datum/organ/external))
		if (E.take_damage(brute, burn))
			src.UpdateDamageIcon()
		else
			src.UpdateDamage()
	else
		return 0
	return

/mob/living/carbon/human/proc/HealDamage(zone, brute, burn)

	var/datum/organ/external/E = src.organs[zone]
	if (istype(E, /datum/organ/external))
		if (E.heal_damage(brute, burn))
			src.UpdateDamageIcon()
		else
			src.UpdateDamage()
	else
		return 0
	return

/mob/living/carbon/human/proc/UpdateDamage()

	var/list/L = list(  )
	for(var/t in src.organs)
		if (istype(src.organs[t], /datum/organ/external))
			L += src.organs[t]
	src.bruteloss = 0
	src.fireloss = 0
	for(var/datum/organ/external/O in L)
		src.bruteloss += O.brute_dam
		src.fireloss += O.burn_dam
	return

/mob/living/carbon/human/proc/UpdateDamageIcon()
	var/list/L = list(  )
	for (var/t in src.organs)
		if (istype(src.organs[t], /datum/organ/external))
			L += src.organs[t]

	body_standing = list()
	body_lying = list()

	src.bruteloss = 0
	src.fireloss = 0
	var/sex = (src.gender == MALE) ? "M" : "F"

	for (var/datum/organ/external/O in L)
		src.bruteloss += O.brute_dam
		src.fireloss += O.burn_dam

		var/icon/DI = new /icon('icons/mob/dam_human.dmi', "[sex][O.damage_state]")
		DI.Blend(new /icon('icons/mob/dam_mask.dmi', "[sex]_[O.icon_name]"), ICON_MULTIPLY)
		var/icon/DL = new /icon(DI)

		body_standing += DI
		body_lying += flip_icon(DL)

/mob/living/carbon/human/show_inv(mob/user as mob)
	user << browse_rsc('icons/COOL1.gif', "gif.gif")
	user.machine = src
	var/dat = "<HTML><HEAD><meta charset=\"utf-8\" /><STYLE>\
	td{border:1px solid crimson;width:125px;}\
	div{font-size: 16px;font-weight: 500;color:red;} td{text-align:center}a{color:white;}\
	body{font-size:8px;background-color:black;color:silver;font-family:'Courier New',monospace;}\
	</STYLE></HEAD><BODY><CENTER><TABLE><TR>"
	dat+="<TD>RIGHT</TD><TD>[src.name]</TD><TD>LEFT</TD></TR><TR>\
	<TD><div>Ears</div><a href='?src=\ref[src];item=ears'>[(ears ? ears.name : "---")]</TD>\
	<TD><div>Head</div><a href='?src=\ref[src];item=head'>[(head ? head.name : "---")]</TD>\
	<TD><div>Eyes</div><a href='?src=\ref[src];item=eyes'>[(glasses ? glasses.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Back</div><a href='?src=\ref[src];item=back'>[(back ? back.name : "---")]</TD>\
	<TD><div>Mask</div><a href='?src=\ref[src];item=mask'>[(wear_mask ? wear_mask.name : "---")]</TD>\
	<TD><div>Suit</div><a href='?src=\ref[src];item=suit'>[(wear_suit ? wear_suit.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Hand</div><a href='?src=\ref[src];item=r_glove'>[(r_glove ? r_glove.name : "---")]</TD>\
	<TD><div>Neck</div><a href='?src=\ref[src];item=neckwear'>[(neck ? neck.name : "---")]</TD>\
	<TD><div>Hand</div><a href='?src=\ref[src];item=l_glove'>[(l_glove ? l_glove.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Belt</div><a href='?src=\ref[src];item=belt'>[(belt ? belt.name : "---")]</TD>\
	<TD><div>Top</div><a href='?src=\ref[src];item=uniform'>[(w_uniform ? w_uniform.name : "---")]</TD>\
	<TD><div>Store</div><a href='?src=\ref[src];item=wallet'>[(wallet ? wallet.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Sock</div><a href='?src=\ref[src];item=r_sock'>[(r_sock ? r_sock.name : "---")]</TD>\
	<TD><div>Pants</div><a href='?src=\ref[src];item=trousers'>[(trousers ? trousers.name : "---")]</TD>\
	<TD><div>Sock</div><a href='?src=\ref[src];item=l_sock'>[(l_sock ? l_sock.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Shoe</div><a href='?src=\ref[src];item=r_shoe'>[(r_shoe ? r_shoe.name : "---")]</TD>\
	<TD><div>Under</div><a href='?src=\ref[src];item=underwear'>[(uwear ? "Underwear" : "---")]</TD>\
	<TD><div>Shoe</div><a href='?src=\ref[src];item=l_shoe'>[(l_shoe ? l_shoe.name : "---")]</TD>\
	</TR><TR>\
	<TD><div>Holding</div><a href='?src=\ref[src];item=r_hand'>[(r_hand ? r_hand.name : "---")]</TD>\
	<TD><div><a href='?src=\ref[src];item=pockets'>Pockets</A><BR>---<BR><a href='?src=\ref[src];item=handcuff'>Restraints</A></TD>\
	<TD><div>Holding</div><a href='?src=\ref[src];item=l_hand'>[(l_hand ? l_hand.name : "---")]</TD>\
	</TR></TABLE></CENTER></BODY></HTML>"
	user << browse(dat, "window=mob[src.name];size=400x450")
	onclose(user, "mob[src.name]")
	return

/proc/flip_icon(var/icon/I)
	if(isicon(I))
		I.Turn(90)
		I.Shift(EAST, 1)
		I.Shift(SOUTH, 6)
		return I
	return
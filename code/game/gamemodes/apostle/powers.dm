/*
	BURIAL
	AGENT
*/

/mob/proc/burial_help()
	set category = "Burial Agent"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Burial Agent</DIV>Your stats are boosted by +2 and Hand-Eye Coordination	 by +6.<BR>Your holy powers \
allow you to summon powerful <I>Black Keys</I>.<BR>You can also conjure a single set of <I>Holy Armour</I>.<BR>However, this makes \
your identity known to both of your targets.<BR><BR>\
<DIV>Black Keys</DIV>Summon six Vampire Hunting blades which only you may use.<BR>2 minute cooldown.<BR><BR>\
<DIV>Holy Uniform</DIV>Conjure your holy garb to shield yourself from wicked powers.<BR>Single use."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=burialhelp;size=500x300")

/mob/proc/burial_keys()
	set category = "Burial Agent"
	set name = "Black Keys"

	if(!iscarbon(usr))	return
	var/mob/living/carbon/M = usr
	if (M.stunned || M.weakened || M.paralysis || M.lying || M.stat)	return

	if (M.l_hand || M.r_hand)
		M << "[SMAG]My hands need to be empty.[_S]"
		return

	var/counter = 0
	for(var/obj/item/weapon/gun/black_key/BK in world)	counter++
	if(counter >= 2)
		M << "[SMAG]I better grab my Black Keys where I left them.[_S]"
		return

	for(var/i=0, i<2, i++)
		var/obj/item/I = new/obj/item/weapon/gun/black_key(get_turf(M))
		I.attack_hand(M)
		M.swap_hand()
	playsound(M.loc, 'sound/jbsounds/vampire_holypower.ogg', 65)
	M << "<I>You summon 6 [SRED]<B>Black Keys</B>[_S].</I>"

	M.verbs -= /mob/proc/burial_keys
	spawn(1200)	M.verbs += /mob/proc/burial_keys

/mob/proc/burial_clothes()
	set category = "Burial Agent"
	set name = "Holy Uniform"

	if(!ishuman(usr))	return
	var/mob/living/carbon/human/M = usr

	if (M.stunned || M.weakened || M.paralysis || M.lying || M.stat)	return

	playsound(M.loc, 'sound/jbsounds/vampire_holygarb.ogg', 75)
	new/obj/overlay/poof(get_turf(M))

	for (var/obj/item/thing in list(M.wear_suit, M.w_uniform, M.neck))
		if(thing)
			M.drop_from_slot(thing)
			del(thing)

	if(M.gender == FEMALE)
		for (var/obj/item/thing in list(M.l_shoe, M.r_shoe))
			if(thing)
				M.drop_from_slot(thing)
				del(thing)
		M.equip_if_possible(new/obj/item/clothing/shoes/church(M), slot_l_shoe)
		M.equip_if_possible(new/obj/item/clothing/shoes/church(M), slot_r_shoe)
		M.tucked = 0

	M.equip_if_possible(new/obj/item/clothing/neck/church(M), slot_neck)
	M.equip_if_possible(new/obj/item/clothing/suit/church(M), slot_wear_suit)
	M.equip_if_possible(new/obj/item/clothing/under/church(M), slot_w_uniform)
	if(M.gender == FEMALE)
		M.wear_suit.icon_state = "churchsuitF"
		M.w_uniform.icon_state = "churchF"

	if (!M.l_hand)		M.equip_if_possible(new/obj/item/weapon/stake(M), slot_l_hand)
	else if (!M.r_hand)	M.equip_if_possible(new/obj/item/weapon/stake(M), slot_r_hand)

	M.verbs -= /mob/proc/burial_clothes

/*
	ITBE
	OPERATIVE
*/
/mob/proc/itbe_help()
	set category = "ITBE Operative"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>ITBE Operative</DIV>As the ITBE Operative, you have a +5 to all stats.<BR>Vampire Hunting gear can be acquired at \
any <I>Student Desk<I>.<BR>However, this makes your identity known to both of your targets.<BR>Remember to \
secure all cadavers in body bags before sunrise.<BR><BR>\
<DIV>Special Deployment</DIV>Deploys an ITBE care package inside the desk you're at.<BR>Single use."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=itbhelp;size=500x300")

/mob/proc/itbe_bag()
	set category = "ITBE Operative"
	set name = "Special Deployment"

	if (usr.stunned || usr.weakened || usr.paralysis || usr.lying || usr.stat || !ishuman(usr))	return

	var/obj/container/classdesk/CD = locate(/obj/container/classdesk) in loc
	if(CD)
		if(CD.contents.len > 6)
			usr << "[SMAG]I need to find an emptier desk.[_S]"
			return

		var/mob/living/carbon/human/M = usr
		var/obj/item/I = (M.wallet) ? M.wallet : null

		for (var/obj/item/T in list(M.glasses,M.belt,M.l_shoe,M.r_shoe,M.l_sock,M.r_sock,M.wear_suit,M.w_uniform,M.neck,M.head,M.trousers))
			if(T)
				M.drop_from_slot(T)
				del(T)

		M.equip_if_possible(new/obj/item/clothing/head/beret(M), slot_head)
		M.equip_if_possible(new/obj/item/clothing/glasses/sun(M), slot_glasses)
		M.equip_if_possible(new/obj/item/clothing/shoes/itbe(M), slot_l_shoe)
		M.equip_if_possible(new/obj/item/clothing/shoes/itbe(M), slot_r_shoe)
		M.equip_if_possible(new/obj/item/clothing/suit/itbe(M), slot_wear_suit)
		if(M.gender == MALE)
			M.equip_if_possible(new/obj/item/clothing/bottom/khakis(M), slot_bottom)
			M.equip_if_possible(new/obj/item/clothing/under/blackturtleneck(M), slot_w_uniform)
		else					M.equip_if_possible(new/obj/item/clothing/under/leotard(M), slot_w_uniform)

		var/obj/item/O = new/obj/item/weapon/storage/duffelbag(CD)
		new/obj/overlay/poof(CD.loc)
		if(I)	I.loc = O
		usr.verbs -= /mob/proc/itbe_bag
		playsound(usr.loc, 'sound/jbsounds/poof.ogg', 55)
	else	usr << "[SMAG]I need to find a desk.[_S]"

/*
	DEAD
	APOSTLE
*/
/mob/proc/apostle_help()
	set category = "Dead Apostle"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>Dead Apostle</DIV>Your unarmed attacks will default to biting.<BR>Be careful not to reveal your identity so soon.<BR>\
To drain blood from Students, you will have to bite them in the neck by targetting the head while using the Harm intent.<BR>\
Avoid silver, ITBE operatives and walking out into the sunlight. Use the powers at your disposal to guarantee your survival:<BR><BR>\
<DIV>Super Regeneration</DIV>Heal yourself with the blood you've acquired.<BR>5 second cooldown. Can be used when downed.<BR><BR>\
<DIV>Eye Ray (30ml)</DIV>Fire a blinding and scorching ray from your lifeless eyes.<BR>Requires a target.<BR><BR>\
<DIV>Familiar Getaway (60ml)</DIV>Vanish into smoke and invoke three hostile familiars.<BR>5 minute cooldown.<BR><BR>\
<DIV>Make Ghoul (70mL)</DIV>Grab an unconscious victim and turn them into an Eternal Slave.<BR>Ghouls you create are hopelessly bound \
to your bidding.<BR><BR>\
<DIV>Adrenaline Rush (100mL)</DIV>Focus your willpower into greatly improving all your capabilities.<BR>5 minute cooldown.\
<DIV>Protective Armor (300mL)</DIV>Summon garb to protect you from blows and Silver weapons."
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=apostlehelp;size=500x500")

/mob/proc/apostle_eye_ray(mob/target as mob in oview())
	set category = "Dead Apostle"
	set name = "Eye Ray (30)"
	set desc = ""

	var/mob/living/carbon/human/V
	if(ishuman(usr)) V = usr
	else	return

	if(V.stat || V.paralysis)	return

	if(V.culprit_points < 3)
		V << "[SMAG]<B>Not enough blood.</B>[_S]"
		return

	V.visible_message("[SRED][chaticon(V)]'s eyes emit a blinding light![_S]")
	for(var/mob/M in oview(src))	flick("flash",M.flash)
	create_beam(V, target, /obj/beam/a_laser/vamp)
	V.culprit_points -= 3
	playsound(V.loc, 'sound/jbsounds/vampire_laser.ogg', 75)
	return 1


/mob/proc/apostle_ghoulize()
	set category = "Dead Apostle"
	set name = "Make Ghoul (70)"

	var/mob/living/carbon/human/V
	if(ishuman(usr)) V = usr
	else	return

	if(V.stat || V.paralysis || V.weakened || V.stunned || V.lying)	return

	if(V.culprit_points < 7)
		V << "[SMAG]<B>Not enough blood.</B>[_S]"
		return

	if (!isgrab(V.equipped()))
		V << "[SMAG]I have to firmly hold someone first.[_S]"
		return

	var/obj/item/weapon/grab/G = V.equipped()
	if(!ishuman(G.affecting))	return
	var/mob/living/carbon/human/M = G.affecting

	if(!M.stat)
		V << "[SMAG]They mustn't be conscious for this![_S]"
		return

	if (ishuman(M) && M.mind && !M.mind.special_role)
		V.visible_message("[chaticon(V)] throws a chilling glare at [chaticon(M)].")
		if(!do_after(V,100))	return

		if(M.ghost)	M.ghost.reenter_corpse()

		if(!M.client)
			V << "[SMAG]<I>This one is useless to me.</I>[_S]"
			return

		V.drop_item()
		V.culprit_points -= 7
		M.revive()
		M.stunned += 3
		M.mind.special_role = "Ghoul"
		M.mind.tag = "[chaticon(V, rn=1)] "
		M.a_intent = "hurt"
		M.hud_used.action_intent.icon_state = "harm"
		flick("flash",M.flash)

		M << sound('sound/jbsounds/vampire_ghoul.ogg',volume=65)
		V << sound('sound/jbsounds/vampire_ghoul.ogg',volume=65)
		M << "<BR><CENTER><B><FONT COLOR=maroon>You are a GHOUL.</B><BR><B>[V.gender == MALE ? "Master" : "Mistress"] [chaticon(V, rn=1)]</B> \
now holds complete control over your miserable existence. In this new wretched form, you obey all of [his(V)] commands and crush anyone who \
could compromise [his(V)] safety, even if it means you'll get crushed as well.</FONT><BR></CENTER><BR>"
		V << "[SRED][chaticon(M)] is now your Ghoul. Communicate with your Ghouls with the <I>Ghoul Telepathy</I> command and order [him(M)] \
around as you please; they have no choice but to serve you.[_S]"

		V.verbs += /mob/proc/apostle_punish
		V.verbs += /mob/proc/apostle_telepathy
	else	V << "[SMAG]<I>This one is useless to me.</I>[_S]"

/mob/proc/apostle_heal()
	set category = "Dead Apostle"
	set name = "Super Regeneration"

	if(locate(/obj/item/weapon/stake) in usr)
		usr << "[SBLU]<B>The stake in your heart prevents you from mustering up your strength.</B>[_S]"
		return

	if(ishuman(usr))
		var/mob/living/carbon/human/V = usr

		V.verbs -= /mob/proc/apostle_heal

		V.oxyloss = 0
		V.toxloss = 0

		for(var/t in V.organs_bleeding)
			if (istype(V.organs_bleeding[t], /datum/organ/external))
				var/datum/organ/external/E = V.organs_bleeding[t]
				E.bleeding = 0
				V.organs_bleeding.Remove(t)

		for(var/t in V.organs)
			if (istype(organs[t], /datum/organ/external))
				var/datum/organ/external/E = V.organs[t]
				E.heal_damage(V.get_stat("HT"),V.get_stat("HT"))

		V.updatehealth()
		V.UpdateDamageIcon()

		V.stunned = max(V.stunned-V.get_stat("HT"),0)
		V.weakened = max(V.weakened-V.get_stat("HT"),0)
		V.paralysis = max(V.paralysis-V.get_stat("HT"),0)

		V << "[SGRN]<I>You feel better.</I>[_S]"
		V << sound('sound/jbsounds/vampire_powerup.ogg',volume=60)

		spawn(50)	V.verbs += /mob/proc/apostle_heal

/mob/proc/apostle_stat_boost()
	set category = "Dead Apostle"
	set name = "Adrenaline Rush (100)"

	if(usr.stat || usr.paralysis)	return

	if(locate(/obj/item/weapon/stake) in usr)
		usr << "[SBLU]<B>The stake in your heart prevents you from mustering up your strength.</B>[_S]"
		return

	if(ishuman(usr))
		var/BST = rand(5,10)
		var/mob/living/carbon/human/V = usr

		if(V.culprit_points < 10)
			V << "[SMAG]<B>Not enough blood.</B>[_S]"
			return

		V.verbs -= /mob/proc/apostle_stat_boost

		for(var/A in stats)	V.stat_alt(A, BST, 600)
		V << "[SGRN]<I>You feel an increase in your Genki.</I>[_S]"
		V << sound('sound/jbsounds/vampire_powerup.ogg',volume=60)
		V.culprit_points -= 10

		spawn(600)
			V << "[SBLU]<I>The rush is over.</I>[_S]"
			V << sound('sound/jbsounds/vampire_powerup.ogg',volume=60)

		spawn(3600)	V.verbs += /mob/proc/apostle_stat_boost

/mob/proc/apostle_telepathy()
	set category = "Dead Apostle"
	set name = "Ghoul Telepathy"

	if(usr.stat || usr.paralysis || usr.sleeping)	return

	var/list/L = list()
	for(var/mob/M in world)	if(M.mind && M.mind.special_role == "Ghoul")	L.Add(M)

	if(L.len)
		var/choice = input(usr,"Send a message.","Ghoul Telepathy",null) as text|null
		if(choice)
			var/mob/speak_to
			if(L.len == 1)	speak_to = pick(L)
			else			speak_to = input(usr,"Who will hear it?","Ghoul Telepathy",null) as null|anything in L

			if(speak_to && speak_to.mind.special_role == "Ghoul")
				speak_to << "<B>A commanding voice tells you:</B> <I>[choice]</I>"
				usr << "<B>You tell [speak_to]:</B> <I>[choice]</I>"
	else	usr << "[SRED]No one is there to hear you.[_S]"
	return 1

/mob/proc/apostle_punish()
	set category = "Dead Apostle"
	set name = "Ghoul Punishment"

	if(usr.stat || usr.paralysis || usr.sleeping)	return

	var/list/L = list()
	for(var/mob/living/carbon/human/M in world)	if(M.mind && M.mind.special_role == "Ghoul")	L.Add(M)

	if(L.len)
		var/mob/choice = input(usr,"Select a Ghoul to punish.","Ghoul Punishment",null) as null|anything in L
		if(choice && ismob(choice))
			usr.emote("snap")
			choice.gib()
	return 1

/mob/proc/apostle_bat()
	set category = "Dead Apostle"
	set name = "Familiar Getaway (60)"

	var/mob/living/carbon/human/V
	if(ishuman(usr)) V = usr
	else	return

	if(V.stat || V.paralysis || V.weakened || V.stunned || V.lying || V.invisibility == INVISIBILITY_INVIS || V.alpha == 85)	return

	if(V.culprit_points < 6)
		V << "[SMAG]<B>Not enough blood.</B>[_S]"
		return

	V.verbs -= /mob/proc/apostle_bat
	playsound(V.loc, 'sound/jbsounds/vampire_evade.ogg', 75)

	var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
	S.set_up(1,0,V.loc,null)
	S.start()

	for(var/i=0, i<3, i++)
		var/turf/T = locate(V.x + rand(-1,1), V.y + rand(-1, 1), V.z)
		if(isturf(T))
			var/obj/critter/bat/B
			B = new/obj/critter/bat(T)
			B.name = "Bat ([ascii2text(rand(65,90))])"
			B.friend = V.real_name

	var/INV = V.invisibility
	V << "[SGRN]<B>You are temporarily invisible to others!</B>[_S]"
	V.invisibility = INVISIBILITY_INVIS
	V.alpha = 85
	V.culprit_points -= 6

	spawn(100)
		if(V)
			V.invisibility = INV
			V.alpha = 255
			V << "[SBLU]<B>You are visible once again.</B>[_S]"

	spawn(1800)	V.verbs += /mob/proc/apostle_bat




/mob/proc/apostle_clothes()
	set category = "Dead Apostle"
	set name = "Protective Armor (300)"

	if(!ishuman(usr))	return
	var/mob/living/carbon/human/M = usr

	if (M.stunned || M.weakened || M.paralysis || M.lying || M.stat)	return

	if(M.culprit_points < 30)
		M << "[SMAG]<B>Not enough blood.</B>[_S]"
		return

	playsound(M.loc, 'sound/jbsounds/poof.ogg', 75)
	new/obj/overlay/poof(get_turf(M))

	var/outfit = ""
	if (M.gender == MALE)	outfit = pick("vlov")
	else					outfit = pick("noel","arch")

	switch(outfit)
		if("vlov","arch")
			for (var/obj/item/thing in list(M.w_uniform, M.wear_suit))
				if(thing)
					M.drop_from_slot(thing)
					del(thing)
			M.equip_if_possible(new/obj/item/clothing/under/vampire(M), slot_w_uniform)
			M.equip_if_possible(new/obj/item/clothing/suit/vamp(M), slot_wear_suit)
			M.tucked = 0
		if("noel")
			for (var/obj/item/thing in list(M.wear_suit, M.trousers, M.head, M.w_uniform, M.neck, M.l_sock, M.r_sock))
				if(thing)
					M.drop_from_slot(thing)
					del(thing)
			M.equip_if_possible(new/obj/item/clothing/bottom/vampire(M), slot_bottom)
			M.equip_if_possible(new/obj/item/clothing/suit/vamp(M), slot_wear_suit)
			M.equip_if_possible(new/obj/item/clothing/head/vampribbon(M), slot_head)
			M.trousers.icon_state = "F_vampire"
			M.wear_suit.icon_state = "F_vampire"
			M.tucked = 0

	M.verbs -= /mob/proc/apostle_clothes
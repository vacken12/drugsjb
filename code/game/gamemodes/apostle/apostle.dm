/datum/game_mode/dead_apostle
	name = "Dead Apostle"
	config_tag = "apostle"

/datum/game_mode/dead_apostle/announce()
	world << "<HR>"

/datum/game_mode/dead_apostle/proc/get_possible_candidates()
	var/list/candidates = list()
	for(var/mob/new_player/P in world)	if (P.client && P.ready)	candidates += P.mind
	return candidates

/datum/game_mode/dead_apostle/pre_setup()
	var/list/possible_candidates = get_possible_candidates()
	var/list/special_roles = list("Dead Apostle", "Burial Agent", "ITBE Operative")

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


/datum/game_mode/dead_apostle/post_setup()
	..()

	if(suspects.len == 3 && traitors.len >= 3)
		suspects[1] = traitors[1].current.name
		suspects[2] = traitors[2].current.name
		suspects[3] = traitors[3].current.name

	for(var/datum/mind/traitor in traitors)
		var/dat = ""
		switch(traitor.special_role)

			if("Dead Apostle")
				dat += "[SRED]<B>You are a Dead Apostle.</B><BR>\
Whenever or however you turned no longer matters. What matters now is your insatiable thirst for blood. You’ve \
attempted to keep a low presence disguised as an ordinary JB High student draining as little blood as possible, however tonight you \
must feed or forgo your flawed immortality. Despite these efforts you’ve already noticed it, the way people watch you, the way the room \
stands still when you enter.<BR><BR>You’re not ignorant to the <B>Vampire Hunter sent by the ITBE organization</B> to terminate you, in \
fact you’ve even heard word of a <B>Burial Agent of the Church</B> being dispatched as well.<BR><BR>\
Your enemies are many tonight, however you’re not alone. You’re able to convert <B>Students</B> into <B>Ghouls</B> who will aid you in \
executing all who oppose your quest for immortality.<BR>\
<CENTER><I>Survive the night.</I></CENTER>[_S]"
				traitor.current.become_dead_apostle()


			if("Burial Agent")
				dat += "[SRED]<B>You are a Burial Agent.</B><BR>\
You are a high ranking inquisitor from The Vatican who has gone undercover as a student at JB High in order to combat heresy after local \
priests confirmed the presence of a <B>Dead Apostle</B> on school grounds. Counter intelligence from your fellow executor also confirmed \
the presence of a <B>Vampire Hunter from the secular organization ITBE</B>.<BR><BR>The Church desperately needs a win in this modern age, \
and so you were given a secondary order to kill the infidel. Any direct eyewitness to the <B>Dead Apostle</B> must be convinced to \
forget what they saw through all means necessary.<BR><BR>\
You possess the sacrament for holy armaments, being your garb which will protect you from heresy, and your Black Keys which will combat \
it, both of which may be summoned at will, however any <B>Vampire Hunter</B> or <B>Dead Apostle</B> will easily recognize you for it.<BR>\
<CENTER><I>The Dead Apostle must be executed.<BR><BR>The ITBE Operative must be executed.</I></CENTER>[_S]"
				traitor.current.become_burial_agent()


			if("ITBE Operative")
				dat += "[SRED]<B>You are an ITBE Operative.</B><BR>\
The secular ITBE organization concerned with domestic political threats and international paranormal menaces has recently received \
reports of a <B>Dead Apostle</B> feeding on the student body of JB High. Being the most expendable operative, you were quickly dispatched \
to deal with the problem.<BR><BR>\
You’ve managed to isolate every last suspect in your investigation and taken the extreme measure of executing [teacher_name]-Sensei and \
sealing all of the suspects inside. The ensuing chaos and isolation will drive the <B>Dead Apostle</B> out soon enough. Your informants \
at ITBE have also tipped you off to the likely presence of a <B>Burial Agent from the Vatican.</B><BR><BR>You’ve stashed a duffel bag of \
Vampire Hunting Essentials for this very night (hidden in student desks) however brandishing any of it will likely expose yourself \
to both of your hidden adversaries.<BR>\
<CENTER><I>Ensure the Inquisitor doesn’t survive the night.<BR><BR>Execute the Dead Apostle and his creations.</I></CENTER>[_S]"
				traitor.current.become_itbe()

		traitor.store_memory("[dat]<HR>")
		traitor.current << dat
		traitor.current << "[SBLU]<I>(Use the <B>(HELP)</B> Command in the <B>[traitor.special_role]</B> Tab for tips.)</I>[_S]"


/mob/proc/become_itbe()
	if(src.mind && src.mind.special_role != "ITBE Operative")	src.mind.special_role = "ITBE Operative"
	src.verbs += /mob/proc/itbe_help
	src.verbs += /mob/proc/itbe_bag
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		for(var/A in stats)	H.stat_alt(A, 5)


/mob/proc/become_burial_agent()
	if(src.mind && src.mind.special_role != "Burial Agent")	src.mind.special_role = "Burial Agent"
	src.verbs += /mob/proc/burial_help
	src.verbs += /mob/proc/burial_clothes
	src.verbs += /mob/proc/burial_keys
	//textbook becomes bible
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		for(var/A in stats)	H.stat_alt(A, (A == "HEC") ? 5 : 2)


mob/proc/become_dead_apostle()
	if(src.mind && src.mind.special_role != "Dead Apostle")	src.mind.special_role = "Dead Apostle"
	src.vis_flags = VIS_HIDE	//hiding from mirrors
	src.verbs += /mob/proc/apostle_help
	src.verbs += /mob/proc/apostle_ghoulize
	src.verbs += /mob/proc/apostle_stat_boost
	src.verbs += /mob/proc/apostle_heal
	src.verbs += /mob/proc/apostle_eye_ray
	src.verbs += /mob/proc/apostle_bat
	src.verbs += /mob/proc/apostle_clothes

	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		H.culprit_points += 10

/obj/beam/a_laser/vamp
	Bump(atom/A as mob|obj|turf|area)
		spawn(0)
			if(A && ishuman(A))
				var/mob/living/carbon/human/H = A
				if (istype(H.wear_suit,/obj/item/clothing/suit/church) || istype(H.w_uniform,/obj/item/clothing/under/church))
					H.visible_message("<I>[chaticon(H)] is shielded by Divine Protection!</B></I>")
					playsound(H.loc, 'sound/jbsounds/vampire_holypower.ogg', 65)
					del(src)
					return
				var/dam_zone = pick("chest", "chest", "chest", "groin", "head")
				if (H.organs[dam_zone])
					var/datum/organ/external/affecting = H.organs[dam_zone]
					if (affecting.take_damage(0, 20))	H.UpdateDamageIcon()
					else								H.UpdateDamage()
				H.updatehealth()
			del(src)

/obj/critter/bat
	name = "Bat"
	icon_state = "evilbat"
	desc = "Presumably, a loyal servant of the night."
	attack_sound = 'sound/jbsounds/vampire_bite.ogg'
	health = 30
	aggressive = 1
	defensive = 1
	damage = 4

/obj/item/weapon/stake
	name = "stake"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "stake"
	desc = "Solely for pitching tents."
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_big.ogg')

	force = 1
	throwforce = 10.0

/obj/item/weapon/gun/black_key
	name = "black keys"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "black_key3"
	item_state = "black_key3"
	desc = "Holy throwing blades."
	attack_type = "BLADE"
	force = 9.0
	w_class = 5.0
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	var/count = 3
	var/HEC_req = 15

/obj/item/weapon/gun/black_key/proc/fire_at(atom/target, mob/user)
	src.count--
	src.icon_state = "black_key[count]"
	src.item_state = "black_key[count]"
	user.visible_message("[chaticon(user)] throws a <B>Black Key</B> at [SRED]<B>[target]!</B>[_S]")
	user.friendly_approach(target)
	playsound(user, 'sound/jbsounds/vampire_black_key.ogg', 65, 1)
	create_beam(user, target, /obj/beam/a_laser/black_key)

	if (src.count <= 0)
		user.drop_from_slot(src)
		del(src)
		return
	return

/obj/beam/a_laser/black_key
	name = "Black Key"
	icon_state = "black_key"
	Bump(atom/A as mob|obj|turf|area)
		spawn(0)
			if(A && ishuman(A))
				var/mob/living/carbon/human/H = A

				if (istype(H.wear_suit,/obj/item/clothing/suit/vamp) || istype(H.w_uniform,/obj/item/clothing/under/vampire) ||\
				istype(H.trousers,/obj/item/clothing/bottom/vampire) || istype(H.head,/obj/item/clothing/head/vampribbon))
					H.visible_message("The [src.name] disappears as it hits [SBLU]<I>[chaticon(H)]!</I>[_S]")
					playsound(H.loc, 'sound/jbsounds/vampire_evade.ogg', 85)
					del(src)
					return

				var/damage = rand(8,12)

				if (H.mind && H.mind.special_role == "Dead Apostle")	damage = floor(damage ** 1.25)
				var/dam_zone = pick("chest", "chest", "chest", "groin", "head")
				if (H.organs[dam_zone])
					var/datum/organ/external/affecting = H.organs[dam_zone]
					if (affecting.take_damage(damage, 0))	H.UpdateDamageIcon()
					else									H.UpdateDamage()
				H.updatehealth()
			playsound(src.loc, pick('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg'), 70)
			del(src)


/obj/item/weapon/storage/duffelbag
	name = "duffel bag"
	icon_state = "duffelbag"
	desc = "Easily foldable. Seems the straps are missing."
	flags = FPRINT | TABLEPASS
	w_class = 5.0
	can_hold = list("/obj/item/clothing/suit/itbe","/obj/item/weapon/storage/bodybagbox","/obj/item/weapon/gun/itbegun",\
"/obj/item/weapon/ammo/silver","/obj/item/weapon/holster","/obj/item/weapon/stake","/obj/item/weapon/storage/firstaid")
	New()
		..()
		new/obj/item/weapon/storage/firstaid(src)
		new/obj/item/weapon/storage/bodybagbox(src)
		new/obj/item/weapon/gun/itbegun(src)
		new/obj/item/weapon/magazine/silver(src)
		new/obj/item/clothing/neck/holster(src)
		new/obj/item/weapon/stake(src)

/obj/item/weapon/storage/bodybagbox
	name = "box of bodybags"
	icon_state = "bodybags"
	item_state = "sheet-metal"

/obj/item/weapon/storage/bodybagbox/New()
	..()
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)
	new/obj/item/weapon/bodybag(src)

/obj/closet/bodybag
	name = "bodybag"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bodybag_closed"
	icon_closed = "bodybag_closed"
	icon_opened = "bodybag_open"
	desc = "You feel like you're only a few bad choices away from sleeping in this."
	density = 0
	anchored = 0.0

	close()
		if(..())
			density = 0
			return 1
		return 0

	MouseDrop(over_object, src_location, over_location)
		..()
		if ((over_object == usr && (in_range(src, usr) || usr.contents.Find(src))))
			if(!ishuman(usr) || opened || contents.len)	return
			usr.visible_message("[SBLU][chaticon(usr)] folds up [src].[_S]")
			new/obj/item/weapon/bodybag(get_turf(src))
			spawn(0)	del(src)
			return
		return

/obj/item/weapon/bodybag
	name = "body bag"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bodybag"
	desc = "You feel like you're only a few bad choices away from sleeping in this."
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg')

	attack_self(mob/user)
		new/obj/closet/bodybag(user.loc)
		user.drop_from_slot(src)
		del(src)
		return

/obj/item/weapon/gun/itbegun
	name = "ITBE-M1911"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "holygun0"
	desc = "A gun specially designed by the ITBE Corporation for shooting rubber bullets."
	w_class = 4.0
	var/state = "holygun"
	var/silencer = ""
	var/cocked = 0.0
	var/obj/item/weapon/magazine/mag = null

/obj/item/weapon/gun/itbegun/New()
	..()
	if(src.name == "ITBE-M1911" && ticker && ticker.mode && ticker.mode.name == "Heist")	src.mag = new/obj/item/weapon/magazine(src)
	src.update_icon()

/obj/item/weapon/gun/itbegun/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (mag && M == user && ishuman(M))
		if(M.zone_sel && M.zone_sel.selecting == "mouth")
			var/mob/living/carbon/human/H = M
			var/datum/organ/external/E = H.organs["head"]
			if(E)
				H.visible_message("[SRED]<I>[chaticon(H)] places [chaticon(src)] in [his(H)] mouth...</I>[_S]")
				if(!do_after(H, 60))
					H.visible_message("[SGRN][chaticon(H)] gives up.[_S]")
					return

				if (!mag || (mag && !mag.bullets) || !cocked)
					playsound(user, 'sound/weapons/empty.ogg', 25, 1)
					return

				H.visible_message("[SRED]<B>[chaticon(H)] shoots [himself(H)] in the mouth with [chaticon(src)]!</B>[_S]")
				playsound(H.loc, (silencer ? 'sound/jbsounds/gunshot_s.ogg' : 'sound/jbsounds/gunshot.ogg'), 100, 1, gs=!silencer)
				for (var/mob/N in viewers(H))	if(N.flash)	flick("gunflash", N.flash)
				src.mag.bullets--
				src.update_icon()
				E.take_damage(0, rand(125,175))
				E.bleed(75)
				H.UpdateDamageIcon()
				H.updatehealth()
				return
	else if (user.a_intent == "hurt" && M != user)
		return src.afterattack(M, user, 0)
	..()

/obj/item/weapon/gun/itbegun/proc/update_icon()
	if(!src.mag)	src.icon_state = "[state]0"
	else			src.icon_state = "[state][src.mag.bullets ? "1" : "0"]"
	src.overlays.Cut()
	if(src.silencer)
		var/PX = 0.0
		switch(state)
			if("nambu")	PX = 5
			if("nambu")	PX = 6
			if("holygun")	PX = 7
		var/image/I = image(icon, icon_state="[silencer]overlay")
		I.pixel_x = PX
		src.overlays += I

/obj/item/weapon/gun/itbegun/MouseDrop(obj/over_object as obj)
	if (ishuman(usr) && src.mag)
		var/mob/living/carbon/human/M = usr
		if (!istype(over_object, /obj/screen))	return ..()
		if (!M.restrained() && !M.stat && src.loc == M && ( (over_object.name == "Holding (Right)" && !M.r_hand && src == M.l_hand) || \
(over_object.name == "Holding (Left)"  && !M.l_hand && src == M.r_hand) )  )
			var/obj/item/weapon/magazine/I = src.mag
			playsound(M.loc, 'sound/jbsounds/pickup.ogg', 40, 1)
			M << "[SBLU]You remove [chaticon(I)] from [chaticon(src)].[_S]"
			src.mag = null
			I.loc = M
			I.layer = 20
			if		(src == M.l_hand)	M.r_hand = I
			else if	(src == M.r_hand)	M.l_hand = I
			src.update_icon()
			M.update_clothing()
			playsound(M.loc, 'sound/jbsounds/gun_magout.ogg', 90)
			return
	return

/obj/item/weapon/gun/itbegun/attack_self(mob/user as mob)
	if(!cocked)
		user << "[SBLU]You cock [chaticon(src)].[_S]"
		cocked = 1.0
		playsound(user.loc, 'sound/jbsounds/gun_cock.ogg', 90)
	..()
	return

/obj/item/weapon/gun/itbegun/examine()
	set src in usr
	if(mag)
		src.desc = initial(desc) + " [src.mag.bullets] [src.mag.bullet_name][src.mag.bullets == 1 ? "" : "s"] left."
	else
		src.desc = "There is no magazine currently loaded."
	..()
	return

/obj/item/weapon/gun/itbegun/attackby(obj/item/weapon/magazine/W as obj, mob/user as mob)
	if (istype(W, /obj/item/weapon/magazine))
		if(!src.mag)
			user.drop_from_slot(W)
			W.loc = src
			src.mag = W
			user << "[SBLU]You insert [chaticon(W)][_S] ([W.bullets] [W.bullet_name][W.bullets == 1 ? "" : "s"]) [SBLU]into \
			[chaticon(src)].[_S]"
			playsound(user.loc, 'sound/jbsounds/gun_magin.ogg', 90)
		else
			if (src.mag.bullets >= src.mag.max_bullets)
				user << "[SMAG]The current magazine is already fully loaded.[_S]"
				return 1

			if (W.bullets <= 0)
				user << "[SMAG]Shit! The [chaticon(W, 1)] is empty.[_S]"
				return 1

			if (W.bullet_type != src.mag.bullet_type)
				user << "[SMAG]This uses a different type of bullet. I better unload the gun first.[_S]"
				return 1

			var/reloaded = (src.mag.max_bullets - src.mag.bullets)
			src.mag.bullets += reloaded
			W.bullets -= reloaded
			user << "[SBLU]You reload [reloaded] [src.mag.bullet_name][reloaded == 1 ? "" : "s"] into [chaticon(src)].[_S]"
		src.update_icon()
		return 1
	else if(istype(W,/obj/item/weapon/silencer))
		user.drop_from_slot(W)
		user.visible_message("[SRED][chaticon(user)] attached [chaticon(W)] to [chaticon(src)].[_S]",
		"[SBLU]You attach [chaticon(W)] to [chaticon(src)].[_S]")
		src.silencer = W.icon_state
		del(W)
		src.update_icon()
		return 1
	..()

/obj/item/weapon/gun/itbegun/afterattack(atom/target as mob|obj|turf|area, mob/user as mob, flag)
	if (flag)	return

	if (!mag || (mag && !mag.bullets) || !cocked)
		playsound(user, 'sound/weapons/empty.ogg', 25, 1)
		return

	user.visible_message("[SRED][chaticon(user)] fires [chaticon(src)]![_S]")
	playsound(user.loc, (silencer ? 'sound/jbsounds/gunshot_s.ogg' : 'sound/jbsounds/gunshot.ogg'), 100, 1, gs=!silencer)
	for (var/mob/M in viewers(user))	if(M.flash)	flick("gunflash", M.flash)
	src.mag.bullets--
	if(!src.mag.bullets && src.cocked)	src.cocked = 0.0
	src.update_icon()
	create_beam(user, target, src.mag.bullet_type)
	new src.mag.casing_type(get_turf(src))
	return

/proc/create_beam(mob/user as mob, atom/target as atom, beam_type=/obj/beam/a_laser)
	var/turf/U = get_turf(user)
	var/turf/T = get_turf(target)
	if (!U || !T || U == T)	return
	var/obj/beam/a_laser/A = new beam_type(U)
	if(user.zone_sel)	A.target_limb = user.zone_sel.selecting
	A.shot_at = target
	A.current = T
	A.yo = T.y - U.y
	A.xo = T.x - U.x
	A.process()
	return A
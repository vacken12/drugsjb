/obj/item
	name = "item"
	icon = 'icons/obj/items.dmi'
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	filters = filter(type="drop_shadow", size=1, x=0)
	var/icon_old = null
	var/force = 0.0
	var/item_state = ""
	var/damtype = "brute"
	var/throwforce = 5
	var/list/dropsound = list('sound/jbsounds/drop_verylight.ogg')
	var/list/hitsound = list()
	var/list/attack_verb = list()
	var/attack_type = "NONE" //"BLUNT" -- "BLADE" -- "CUT"
	var/w_class = 3.0
	flags = FPRINT | TABLEPASS
	var/slot_flags = 0
	var/removable = 1.0
	var/mob/thrower = null

/obj/item/proc/process()
	processing_items.Remove(src)

	return null

/obj/item/proc/attack_self()
	return

/obj/item/proc/dropped(mob/user as mob)
	return

/obj/item/proc/pickup(mob/user)
	if(istype(src.loc,/atom))	user.friendly_approach(src.loc)
	playsound(get_turf(src), 'sound/jbsounds/pickup.ogg', 15, 1)
	src.vis_contents.Cut()
	return

/obj/item/proc/equipped(var/mob/user, var/slot)
	user.visible_message("[SBLU][chaticon(user)] puts on the [chaticon(src,1)].[_S]","[SBLU]You put on the [src.name].[_S]")
	playsound(user.loc, 'sound/jbsounds/clothing1.ogg', 50, 0)
	return

/obj/item/proc/afterattack()
	return

/obj/item/proc/can_remove(mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/I
		if(src == H.l_hand || src == H.r_hand)															return 1
		else if(!src.removable)																			I = src
		else if(src == H.w_uniform && H.wear_suit)														I = H.wear_suit
		else if(src == H.uwear && H.trousers && !istype(H.trousers, /obj/item/clothing/bottom/skirt))	I = H.trousers
		else if(src == H.l_sock && H.l_shoe)															I = H.l_shoe
		else if(src == H.r_sock && H.r_shoe)															I = H.r_shoe
		if(isobj(I))
			if(I != src)	H << "[SMAG]I better take off my [chaticon(I,1)] first.[_S]"
			if(H.client)
				for(var/obj/screen/S in H.client.screen)
					if(S.screen_loc == screen_loc)
						S.error(H)
						break
			return 0
	user << "[SBLU]You start taking off your [name]...[_S]"
	user << 'sound/jbsounds/clothing_wearing.ogg'
	if(istype(src,/obj/item/clothing/glasses/blindfold) || istype(src,/obj/item/weapon/handcuffs/tape))	return do_after(user, 50)
	return do_after(user, 15)

/obj/item/proc/can_put_on(mob/user as mob, text, obj/screen/S)
	if(istext(text) && ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/I
		switch(text)
			if("Uniform")		if(H.wear_suit)															I = H.wear_suit
			if("Underwear")		if(H.trousers && !istype(H.trousers, /obj/item/clothing/bottom/skirt))	I = H.trousers
			if("Left Sock")		if(H.l_shoe)															I = H.l_shoe
			if("Right Sock")	if(H.r_shoe)															I = H.r_shoe
		if(isobj(I))
			H << "[SMAG]I better take off my [chaticon(I,1)] first.[_S]"
			if(S)	S.error(H)
			return 0
	user << "[SBLU]You start putting on the [name]...[_S]"
	user << 'sound/jbsounds/clothing_removing.ogg'
	return do_after(user, 20)

/obj/item/verb/move_to_top()
	set name = "Move to Top"
	set category = null
	set src in oview(1)

	if(!istype(src.loc, /turf) || usr.stat || usr.restrained() )
		return

	var/turf/T = src.loc

	src.loc = null

	src.loc = T

/obj/item/examine()
	set src in view()

	if (!usr || usr.blinded || (usr.stat && !isghost(usr)))	return
	var/t = "huge"
	switch(src.w_class)
		if(1.0)	t = "tiny"
		if(2.0)	t = "small"
		if(3.0)	t = "normal-sized"
		if(4.0)	t = "bulky"
	if ((usr.mutations & 16) && prob(50)) t = "funny-looking"
	usr << "<B>This is [chaticon(src,name=1,an=1)]. It's [t].</B>[src.desc ? "<BR><I>[desc]</I>" : ""]"
	usr << sound('sound/jbsounds/examine.ogg', volume=45)
	if(src.desc && isturf(src.loc))	new/obj/maptexttest(src.desc, src, 1, can_hear=list(usr))
	return 1

/obj/item/attack_hand(mob/user as mob)
	if(user.equipped())	return
	var/obj/O

	if (istype(src.loc, /obj/item/weapon/storage) || istype(src.loc, /obj/container))
		O = src.loc
		for(var/mob/M in range(1, src.loc))	if (M.s_active == src.loc)	if (M.client)	M.client.screen -= src
	src.throwing = 0
	if (ismob(src.loc))
		if(src.loc == user)
			if(!src.can_remove(user))	return
			if(!(user.l_hand == src || user.r_hand == src) && !istype(src,/obj/item/weapon/sheet/yen))
				user.visible_message("[SRED][chaticon(user)] takes off the [chaticon(src,1)].[_S]","[SRED]You take off the [src.name].[_S]")
			user.u_equip(src)
			playsound(src.loc, 'sound/jbsounds/clothing.ogg', 50, 0)
		else	return
	else	src.pickup(user)

	if(user.hand)		user.l_hand = src
	else				user.r_hand = src
	src.loc = user
	src.layer = 20
	set_pix_x_y(0, 0)
	user.update_clothing()
	if(O)	O:update_inv(user)
	return

/obj/item/proc/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (!M)	return
	if (isnoise(M))	return

	var/power = src.force
	var/dmg_to_bleed = 8

	/*			JB HIGH RULES			*/
	if(ishuman(M) && ishuman(user))
		var/mob/living/carbon/human/Victm = M
		var/mob/living/carbon/human/Attkr = usr

		if(ticker && ticker.round_special == "Shounen High" && !istype(src,/obj/item/weapon/stake) && !istype(src,/obj/item/weapon/armblade) \
&& !(user.mind && user.mind.special_role == "Sleeper"))
			var/list/L = list("DISHONORABLE!","SHAMEFUL!","No. I MUSTN'T!","My fists make better weapons!","I don't need this puny thing!",\
			"I'D RATHER FIGHT LIKE A [user.gender == FEMALE ? "WO" : ""]MAN!")
			Attkr << "[SMAG][pick(L)][_S]"
			return 0
		if(ticker && ticker.round_special == "Suicide Club" && Victm.real_name == ticker.RS_mod && Attkr.mind && \
Attkr.mind.assigned_role == "Suicide Club")
			Attkr << "[SMAG]<B><I>No! I've made an oath to never touch this disgusting creature!</I></B>[_S]"
			return 0

		if(!src.force)	power = rand(1,2*src.w_class)

		var/To_Hit		= rand(Victm.get_stat("HEC"),Victm.get_stat("HEC")*5)
		var/Attack_Roll	= rand(Attkr.get_stat("HEC"),(Attkr.get_stat("HEC")**1.2)*5)
		var/Dmg_Mod		= 0.0
		var/Dmg_Resist	= max( floor( Victm.get_stat("HT") / (rand(15,45) / 10) ) , 0)

		if(attack_type == "BLADE" && Attkr.special == "KENDO CLUB")
			Attack_Roll += rand(1,(Attkr.get_stat("HEC")**1.2))
			Dmg_Mod = floor(rand(0,Attkr.get_stat("HEC"))/3)

		else if(attack_type == "CUT" && Attkr.special == "AXERMAN")
			Attack_Roll += rand(1,(Attkr.get_stat("HEC")**1.2))
			Dmg_Mod = floor(rand(0,Attkr.get_stat("HEC")+Attkr.get_stat("POW"))/6)

		else if(attack_type == "BLUNT" && Attkr.special == "BATTER")
			Attack_Roll += rand(1,(Attkr.get_stat("HEC")**1.2))
			Dmg_Mod = floor(rand(0,Attkr.get_stat("POW"))/5)

		if(Victm.lying || Victm.stunned)				To_Hit /= (rand(5,25) / 10)
		if(Victm.stat)									To_Hit =  0
		if(Victm.l_move_time + 50 < world.timeofday)	Attack_Roll *= (rand(10,15) / 10)
		if(Attkr.fix_dir)
			Attack_Roll += rand(10,15)
			Dmg_Mod += rand(0,2)
		if(Attkr.disguised_as_kumakuro())	return
		if( (istype(src,/obj/item/weapon/twohanded/chainsaw) || istype(src,/obj/item/weapon/twohanded/katana)) && Attkr.mind && \
!Attkr.mind.accomplice_to && !Attkr.mind.special_role )	Attack_Roll /= rand(2,3)

		power += Dmg_Mod + (floor(Attkr.get_stat("POW")/rand(2,4)))
		power = max(1,power-Dmg_Resist) //might be redundant		//Dmg_Resist = min(Dmg_Resist,ceil(power/2))

//		world<< "<FONT COLOR=#FF0000>TH: [To_Hit]</FONT> <FONT COLOR=#00FF00>ATKROLL: [Attack_Roll]</FONT> \
<FONT COLOR=#0000FF>DMG_MOD: [Dmg_Mod]</FONT> <FONT COLOR=#FF00FF>DMG_RES: [Dmg_Resist]</FONT> <FONT COLOR=#FFFF00>DAM: [power]</FONT>"


		if(Attack_Roll < To_Hit)
			M.visible_message("[SRED]<I>[chaticon(M)] [!M.lying ? "dodges" : "avoids"] [chaticon(user)]'s attack with [src]!</I>[_S]")
			playsound(M.loc, 'sound/jbsounds/blade2.ogg', 75, 0)
			user.approach_animation(M)
			return

	M.atk_anim(src, params)
	if (src.hitsound.len)	playsound(src.loc, pick(hitsound), 50)
	user.approach_animation(M)
	if(user.client)	user.client.approach(M.x < user.x, M.y > user.y)
	/////////////////////////
	user.lastattacked = M
	M.lastattacker = user
	/////////////////////////
	if(!ishuman(M))
		M.visible_message("[SRED]<B>[M] has been attacked with [src][user ? " by [user]" : "."]</B>[_S]")

	if (ishuman(M))
		var/mob/living/carbon/human/H = M
		if (ishuman(user))
			if (!( def_zone ))
				var/mob/user2 = user
				var/t = user2:zone_sel.selecting
				if ((t in list( "eyes", "mouth" )))	t = "head"
				def_zone = ran_zone(t)

		if (def_zone != "head" && (src.attack_type == "NONE" || src.attack_type == "BLUNT"))	dmg_to_bleed = 500

		var/datum/organ/external/affecting = H.organs["chest"]
		if (H.organs[def_zone])	affecting = H.organs[def_zone]

		M.visible_message("[SRED]<B>[chaticon(H)] has been [attack_verb.len ? pick(attack_verb) : "attacked"] in the \
		[parse_zone(affecting.name)] with [src][user ? " by [chaticon(user)]" : "."]!</B>[_S]")

		if (istype(affecting, /datum/organ/external))
			var/t_dam = (src.attack_type == "CUT" || src.attack_type == "BLADE") ? affecting.brute_dam : 0 //total damage
			var/b_dam = (src.damtype == "brute" ? power : 0)
			var/f_dam = (src.damtype == "fire" ? power : 0)

			if (affecting.bandages && (src.attack_type == "CUT" || src.attack_type == "BLADE"))
				affecting.bandages = max(0, affecting.bandages - power)
				if(!affecting.bandages)
					H.visible_message("[SRED]<I>[chaticon(user)] cuts apart the bandages on \
				[chaticon(H)]'s [parse_zone(affecting.name)]!</I>[_S]")
					var/obj/item/I = new/obj/item/weapon/bandages(H.loc)
					I.name = "ripped bandage"
					I.icon_state = "bandage"
					I.desc = "Dressing of scarred glory."
					if(affecting.bleeding)	I.add_blood(M)


			if (b_dam > dmg_to_bleed && prob(t_dam+dmg_to_bleed))
				affecting.bleed(power)
				src.add_blood(H)

				//add blood to turfs around
				if (prob(40) && isturf(H.loc))
					var/list/L = list(H.loc)
					for(var/turf/unsimulated/wall/W in range(1,H))	if(W.icon_state in list("wall2","basement","wall2SCR")) L.Add(W)
					pick(L).add_blood(H)

				if (H.wear_suit)	H.wear_suit.add_blood(H)
				if (H.w_uniform)	H.w_uniform.add_blood(H)

				//add blood to user
				if (ishuman(user))
					var/mob/living/carbon/human/user2 = user
					if (user2.hands.dir == SOUTH)
						if (user2.l_glove)	user2.l_glove.add_blood(H)
						else				user2.equip_if_possible(new /obj/item/clothing/gloves/blood(user2), slot_l_glove)
					else if(user2.hands.dir == NORTH)
						if (user2.r_glove)	user2.r_glove.add_blood(H)
						else				user2.equip_if_possible(new /obj/item/clothing/gloves/blood(user2), slot_r_glove)


					if (prob(15))
						if (user2.wear_suit)		user2.wear_suit.add_blood(H)
						else if (user2.w_uniform)	user2.w_uniform.add_blood(H)

						if(prob(80) && user2.trousers)			user2.trousers.add_blood(H)
						else if(prob(80) && user2.wear_mask)	user2.wear_mask.add_blood(H)
						else if(prob(80) && user2.head)			user2.head.add_blood(H)

			affecting.take_damage(b_dam, f_dam, attack_type, (power<12) )

		H.UpdateDamageIcon()

	if(istype(src,/obj/item/weapon/stake) && user.zone_sel.selecting == "chest")
		user.drop_from_slot(src)

		if (istype(M.organs["chest"], /datum/organ/external))
			var/datum/organ/external/temp = M.organs["chest"]
			temp.take_damage(25 ,0)

		if(M.mind && M.mind.special_role == "Dead Apostle")
			user.visible_message("[SRED]\icon[src] The <B>[src.name]</B> impales [chaticon(M)]'s heart![_S]")
			src.loc = M		//loses some abilities when staked
			playsound(src.loc, 'sound/jbsounds/vampire_scream.ogg', 100, 0, 25)
			M.emote("screams!")
			M << "[SMAG]<B>IT HURTS!!! GET IT OUT OF ME!!!</B>[_S]"
		else
			user.visible_message("[SBLU]\icon[src] The old <B>[src.name]</B> breaks apart on impact![_S]")
			playsound(src.loc, 'sound/jbsounds/door_axe.ogg', 80, 0)
			del(src)
		return

	if(M.disguised_as_kumakuro() && ishuman(user))
		var/mob/living/carbon/human/H = user
		H.lastattacker = M
		H.collar_beep()
	return
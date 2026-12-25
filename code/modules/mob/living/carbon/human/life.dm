/mob/living/carbon/human/Life()
	set invisibility = 0
	set background = 1

	if (src.monkeyizing)	return

	src.blinded = 0

	handle_environment()

	handle_chemicals_in_body()

	handle_disabilities()

	handle_regular_status_updates()

	update_clothing()

	if(client)	handle_regular_hud_updates()

	check_if_buckled()


	update_canmove()

	clamp_values()

	for(var/obj/item/weapon/grab/G in src)	G.process()


/mob/living/carbon/human
	proc
		clamp_values()

			stunned = max(min(stunned, 20),0)
			paralysis = max(min(paralysis, 20), 0)
			weakened = max(min(weakened, 20), 0)
			sleeping = max(min(sleeping, 50), 0)
			bruteloss = max(bruteloss, 0)
			toxloss = max(toxloss, 0)
			oxyloss = max(oxyloss, 0)
			fireloss = max(fireloss, 0)


		handle_disabilities()

			if (src.disabilities & 2)
				if ((prob(1) && src.paralysis < 1 && src.r_epil < 1))
					src.visible_message("[SRED]<B>[src] starts having a seizure!</B>[_S]","[SRED]You have a seizure![_S]")
					src.paralysis = max(10, src.paralysis)
					src.make_jittery(1000)

			if (src.mutations & 8 && src.health <= 25)
				src.mutations &= ~8
				src << "[SRED]You suddenly feel very weak.[_S]"
				src.weakened = 3
				emote("collapse")

		update_canmove()
			if(paralysis || stunned || weakened > 1 || buckled || stair_d || (weakened && wet_overlay)) canmove = 0
			else canmove = 1
			update_vision_cone()

		handle_environment()
			if(istype(loc.loc,/area/school/cellar))			denpa_up(0.002, 0.2)
			if(isarea(loc.loc) && src.client && prob(1))	src.loc.loc.Entered(src)

			if(istype(loc.loc,/area/school/freezer) || istype(loc,/obj/closet/fridge) || \
			(ticker.round_special == "Cold Winter" && istype(loc.loc,/area/outside)))
				src.bodytemperature -= (prob(70)) ? 0.01 : 0.02
				if (ticker.RS_mod == "snowstorm" && istype(loc.loc,/area/outside))	src.bodytemperature -= 0.35
				if(src.bodytemperature <= 308.15)
					var/dmg = 0.0
					var/mod = (ticker.RS_mod == "snowstorm" && istype(loc.loc,/area/outside)) ? rand(4,8) : 0
					if(fireloss <= 40)	dmg += rand(0,3+mod)
					else				dmg += rand(0,4+mod) + (rand(-10,10+mod) / 10)
					if(prob(3.3+mod))	src << "[SCYA]A cold wind freezes your bones.[_S]"
					if(prob(5+mod))
						if(jitteriness <= 90) make_jittery(45+mod)
						src.emote("shiver")
					var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_hand", "r_hand", "l_leg", "r_leg", "l_foot", "r_foot",\
					"head","head","head","head","chest","chest","chest","chest","l_hand","l_hand","l_hand","r_hand","r_hand","r_hand")
					if(dmg && src.organs[dam_zone])
						var/datum/organ/external/chest = src.organs[dam_zone]
						chest.take_damage(0, dmg, light=1)
						src.UpdateDamageIcon()
						src.updatehealth()
			else if (istype(loc.loc,/area/school/sauna))
				var/area/school/sauna/S = loc.loc
				if(S.controller && S.controller.temp > src.bodytemperature)
					var/T = (rand(T20C,S.controller.temp) - T0C)/1000
					if(prob(85)) src.bodytemperature += T
				if(src.bodytemperature >= 311 && src.bodytemperature <= 313.5)
					if(prob(2))	src << "[SMAG]<I>The sauna feels really [pick("comfortable","warm","nice")].</I>[_S]"
					else if(prob(2))	src << "[SMAG]<I>I feel more relaxed.</I>[_S]"
				if(src.bodytemperature >= 313.15)
					if(prob(3))	src.emote("sweat")
					else if(prob(4))	src << "[SMAG]<I>The sauna feels hot.</I>[_S]"
				if(src.bodytemperature >= 317.15)
					if(prob(5))	src << "[SRED]<B><I>The sauna feels incredibly hot.</I></B>[_S]"

					var/dmg = floor((src.bodytemperature-T0C)/rand(8,16))
					if(fireloss >= 40)	dmg = floor(dmg/rand(1,2))
					var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_hand", "r_hand", "l_leg", "r_leg", "l_foot", "r_foot",\
					"head","head","head","head","chest","chest","chest","chest","l_hand","l_hand","l_hand","r_hand","r_hand","r_hand")
					if(dmg && src.organs[dam_zone])
						var/datum/organ/external/chest = src.organs[dam_zone]
						chest.take_damage(0, dmg, light=1)
						src.UpdateDamageIcon()
						src.updatehealth()
			else if (istype(loc.loc,/area/outside) && mind && mind.special_role == "Dead Apostle" && mind.assigned_role != "Delinquent")
				if(clock.hours in list(5,6,17,18))
					src.emote("scream")
					playsound(src.loc, 'sound/jbsounds/vampire_scream.ogg', 100, 0, 25)
					src.visible_message("[SRED][chaticon(src)] is vanquished by the sunlight![_S]")

					var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
					S.set_up(1,0,src.loc,null)
					S.start()

					for(var/obj/item/W in src)	if(W.name != "blood")	src.drop_from_slot(W)

					if (src.client)
						var/mob/dead/observer/newmob
						newmob = new/mob/dead/observer(src)
						client.mob = newmob
						mind.transfer_to(newmob)
					del(src)
					return
			else if (src.bodytemperature < 310.055)	src.bodytemperature += 0.01
			else if (src.bodytemperature > 311.055)	src.bodytemperature -= 0.01
			return

		handle_chemicals_in_body()

			if(reagents) reagents.metabolize(src)

			if (src.mind && src.mind.special_role == "Parasite Hunter" && prob(1))
				var/list/L = list()
				var/list/L2 = list()
				for(var/mob/living/carbon/human/H in world)	if(H != src)		L.Add(H.real_name)
				for(var/area/A in world)	L2.Add(A.name)
				var/msg = pick("I think they're looking for me...","Everything will be revealed in due time.","They won't believe me.",\
				"They mustn't know!","Could [pick(L)] be one?","The Ultimate Assimilation...","Work, work, work. Is that what life is?",\
				"They want to probe my intuition...","They want to find out what I know...","I'm here to put an end to this.","Is it true?",\
				"I'm not crazy, damn it!","[pick(L2)]!!!","I am currently in the [pick(L2)].")

				src.parasite_msg("[SRED][msg][_S]")

			if (src.flammable > 0)
				src.flammable--
				if(!src.flammable)
					if(!src.on_fire)	src << "[SMAG]I should be dry now.[_S]"
					src.on_fire = 0.0
				if(src.on_fire)
					playsound(src.loc, 'sound/jbsounds/bodyburn.ogg', 60)
					if(prob(60))		src << "[SMAG]<B>[pick("MY GOD! IT BURNS!!!","HELP!!! HELP!!!!")]</B>[_S]"

					var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_hand", "r_hand", "l_leg", "r_leg", "l_foot", "r_foot",\
					"head","head","head","head","chest","chest","chest","chest","l_hand","l_hand","l_hand","r_hand","r_hand","r_hand")
					if(src.organs[dam_zone])
						var/datum/organ/external/chest = src.organs[dam_zone]
						chest.take_damage(0, rand(4,12))
						src.UpdateDamageIcon()
						src.updatehealth()

			if (src.drowsyness)
				src.drowsyness--
				src.eye_blurry = max(2, src.eye_blurry)
				if (prob(5))
					src.sleeping = 1
					src.paralysis = 5

			confused = max(0, confused - 1)
			if(resting)
				dizziness = max(0, dizziness - 5)
				jitteriness = max(0, jitteriness - 5)
			else
				dizziness = max(0, dizziness - 1)
				jitteriness = max(0, jitteriness - 1)

			src.updatehealth()

			return

		handle_regular_status_updates()
			health = 100 - (oxyloss + toxloss + fireloss + bruteloss)

			if(oxyloss && prob(45) && stat != 2)	oxyloss--
			if(oxyloss > 50) paralysis = max(paralysis, 3)
			if(src.gender == MALE && src.h_scene_meter <= -10)	src.h_scene_meter += (0.02*src.get_stat("HT"))

			if(src.sleeping)
				src.paralysis = max(src.paralysis, 3)
				if (prob(10) && health) spawn(0) emote("snore")
				if (!sleepInt) src.sleeping--

			if(src.paralysis && src.health > -75 && src.stat != 2 && istype(src.loc.loc,/area/school/nurse) && prob(20))
				var/restoration_amt = floor(src.get_stat("HT")/(rand(40,60)/10))
				for(var/t in organs)
					if (istype(organs[t], /datum/organ/external))
						var/datum/organ/external/E = organs[t]
						if(!E.brute_dam && !E.burn_dam)	continue
						E.heal_damage(restoration_amt,restoration_amt)
						break
				if(oxyloss && prob(40))		oxyloss-=restoration_amt
				if(toxloss && prob(80))		toxloss-=restoration_amt
				src.updatehealth()
				src.UpdateDamageIcon()
			else if(organs_bleeding.len)
				for(var/t in organs_bleeding)
					if (istype(organs_bleeding[t], /datum/organ/external))
						var/datum/organ/external/E = organs_bleeding[t]
						if(E.bleeding && prob(10))	E.bleeding()

			if(sleeping_mobs.len)
				if(!src.sleeping && !blinded && (src in sleeping_mobs))
					if(src.mind && src.mind.special_role != "Mastermind")
						src << sound('sound/jbsounds/roundstart_distrust.ogg', volume=85)
						src << "[SRED]The last vision lingering in your memory is that of the chalkboard, slowly fading as you regain your \
senses.<BR><BR>A splitting headache brings you back to the present. The weight around your neck feels like a step closer to Death, \
reinforced by the unmistakable coldness of what you presumed to be the gymnasium.<BR><BR>Looking around however, you find yourself betrayed \
by your very own judgement. Your classmates seem equally dazed, and you feel that feeling of <B>Distrust</B> is just beginning to fester.[_S]"
					sleeping_mobs.Remove(src)
					if(!sleeping_mobs.len && !KK)	spawn(rand(150,300))	new/obj/kumakuro(locate(27,53,2))

			if(src.resting)	src.weakened = max(src.weakened, 2)

			if(health < -100)
				death()
			else if(src.health < 0)
				if(prob(10)) spawn(0) emote("gasp")
				src.oxyloss+=rand(0,1)
				if(src.stat != 2)
					src << sound('sound/jbsounds/heartbeat.ogg',volume=20)
					src.stat = 1
				if(src.health > -25)
					src.weakened = 2
					flick("dithereffect",src.flash)
				else					src.paralysis = max(src.paralysis, 5)

			if (src.parasite_death)	paralysis = 5

			if (src.stat != 2)
				if(!src.stat)	src.update_energy( rand(10,src.get_stat("STA")*2)/10 )

				if(prob(hall_cha*2))
					log_game("DENPA SOUND: [key] (Chance: [hall_cha]) at [time2text(null, "hh:mm.ss")]")
					src.denpa_sound()

				if(prob(hall_cha))
					log_game("DENPA DOOR [denpa_door() ? "SUCCESS" : "FAIL"]: [key] (Chance: [hall_cha]) at [time2text(null, "hh:mm.ss")]")

				if(prob(hall_cha))
					log_game("DENPA HALLUCINATE: [key] (Chance: [hall_cha]) at [time2text(null, "hh:mm.ss")]")
					src.denpa_hallucinate()
					hall_cha *= rand(90,100)/100

				if(prob(hall_cha*0.3))
					log_game("DENPA SURPRISE: [key] (Chance: [hall_cha]) at [time2text(null, "hh:mm.ss")]")
					src.denpa_surprise()
					hall_cha /= rand(2,5)

				if(src.mind && src.mind.special_role == "Sleeper" && prob(hall_cha))
					log_game("SLEEPER DENPA [denpa_s() ? "SUCCESS" : "FAIL"]: [key] (Chance: [hall_cha]) at [time2text(null, "hh:mm.ss")]")

				if (src.paralysis || src.stunned || src.weakened || legs_fucked())
					if (src.stunned > 0)
						src.stunned--
						src.stat = 0
					if (src.weakened > 0)
						src.weakened--

						if(src.weakened > 1 && src.grabbed_by.len)
							for(var/obj/item/weapon/grab/G in src.grabbed_by)	if(G.assailant && G.assailant.loc == src.loc)	src.weakened++

						src.lying = weakened ? 1 : 0
						src.stat = 0
					if (legs_fucked())
						src.lying = 1
					if (src.paralysis > 0)
						src.paralysis--
						src.blinded = 1
						src.lying = 1
						src.stat = 1
					var/h = src.hand
					src.hand = 0
					drop_item()
					src.hand = 1
					drop_item()
					src.hand = h
				else
					src.lying = 0
					src.stat = 0

			else
				src.lying = 1
				src.blinded = 1
				src.stat = 2
				for(var/mob/living/carbon/C in view(7, src))	C.denpa_up(0.005, 0.2)

				if(ticker && ticker.mode && ticker.mode.name == "Delirium")
					var/mob/noise/targeted_by
					for(var/mob/noise/N in world) if(src in N.targets) targeted_by = N

					if(targeted_by && targeted_by.mind && targeted_by.mind.assigned_role == "Fanatic" && src.accessory != "MARKED")
						for(var/obj/item/weapon/paper/P in view(1,src))
							if(P.info && !P.anchored)
								src.accessory = "MARKED"
								P.anchored = 1
								P.icon_state = "paper_stamped"
								targeted_by << "[SRED]<B><I>Target Eliminated:</I></B>[_S] [chaticon(src)]"
								targeted_by.influence(1)
								break
					else if(targeted_by && targeted_by.mind && targeted_by.mind.assigned_role == "Waifu" && src.accessory == "MARKED")
						for(var/mob/living/carbon/human/H in viewers(7,src))
							if(H.stat || H.paralysis || H.blinded || (H.mind && H.mind.special_role))	continue
							targeted_by.targets.Cut()
							targeted_by.targets.Add(H)
							targeted_by.active_target = H
							targeted_by << "[SRED]<B><I>New Target:</I></B>[_S] [chaticon(H)]"
							src.accessory = ""
							break

			if (src.stuttering) src.stuttering--

			if (src.fix_dir)
				if(!src.stat)	src.energy = max(0, src.energy-rand(1,floor(src.get_stat("STA")/1.3)))
				else			src.fight_mode()

			if (istype(src.neck,/obj/item/weapon/brownbelt))	src.oxyloss += rand(3,6)

			if (src.eye_blind)
				src.eye_blind--
				src.blinded = 1

			src.density = !src.lying
			src.layer   = src.lying ? MOB_LAYER-0.01 : MOB_LAYER

			if(istype(src.loc,/turf/unsimulated/floor/pool))
				if(src.lying)
					var/STA = floor((src.get_stat("STA")*(rand(10,15)/10))/10)
					src.oxyloss += max(0,rand(0,3)-STA)
					if(src.oxyloss > 15 && prob(src.oxyloss) && !src.stat)
						var/msg = "It's hard to hold my breath."
						switch(src.oxyloss)
							if(25 to 30)	msg = pick("I feel sick.","I should get up.","I feel short of breath.","My lungs hurt.")
							if(31 to 40)	msg = pick("<I>I better get out!</I>","<I>I can't last much longer here.</I>")
							if(41 to 60)	msg = pick("<B><I>I'm going to die!</I></B>","<B><I>Somebody, help me!</I></B>","<B><I>This is \
							all I can handle!</I></B>","<B><I>My vision is fading.</I></B>","<B><I>My lungs are failing.</I></B>")
						src << "[SMAG][msg][_S]"
				src.update_energy(rand(-1,0))

			if (src.sdisabilities & 1 || istype(src.glasses, /obj/item/clothing/glasses/blindfold) || src.closeEye || istype(src.loc, \
			/obj/closet) || istype(src.glasses, /obj/item/weapon/handcuffs/tape) )
				src.blinded = 1

			if (src.eye_blurry > 0)
				src.eye_blurry--
				src.eye_blurry = max(0, src.eye_blurry)

			if (src.druggy > 0)
				src.druggy--
				src.druggy = max(0, src.druggy)

			return 1

		handle_regular_hud_updates()
			if (src.machine)
				if(get_dist(src,src.machine) > 1)
					if(istype(src.machine,/obj/breaker))					src << browse(null, "window=breaker")
					else if(istype(src.machine,/obj/vending))				src << browse(null, "window=vending")
					else if(istype(src.machine,/obj/item/weapon/game_kit))	src << browse(null, "window=game_kit")
					else if(istype(src.machine,/obj/machinery/stove))		src << browse(null, "window=stove")
					else if(istype(src.machine,/obj/machinery/sauna))		src << browse(null, "window=sauna")
					else if(istype(src.machine,/obj/closet))				src << browse(null, "window=arsenal")
					else if(istype(src.machine,/obj/cctv) && src.client && src.client.eye != src)
						if(src.pain)	flick("static2", src.pain)
						spawn(7)	if(src && src.pain)	flick("blackfadeout", src.pain)
						src << 'sound/jbsounds/static.ogg'
						src.client.eye = src
					else if(istype(src.machine,/obj/jbcomputer))
						winshow(src,"PrincipalPC",0)
						winshow(src,"Hentai",0)
						winshow(src,"SchoolPC",0)
					src.machine = null
				else
					if(istype(src.machine,/obj/cctv))
						var/obj/cctv/S = src.machine
						S.drawmap(src)
					else if(!ismob(src.machine) && !istype(src.machine,/obj/item/weapon/game_kit) && !istype(src.machine,/obj/jbcomputer) && \
					!istype(src.machine,/obj/machinery/door) && !istype(src.machine,/obj/closet) )
						src.machine.attack_hand(src)

			if (src.stat == 2 || src.mutations & 4)
				src.sight |= SEE_TURFS
				src.sight |= SEE_MOBS
				src.sight |= SEE_OBJS
				src.see_in_dark = 8
				src.see_invisible = SEE_INVISIBLE_LIVING

			else if (istype(src.glasses, /obj/item/clothing/glasses/thermal) || src.mutations & 32)
				src.sight |= SEE_MOBS
				src.see_in_dark = 4
				src.see_invisible = SEE_INVISIBLE_MINIMUM
			else if (src.glasses && src.glasses.icon_state == "nvg1")
				src.see_invisible = SEE_INVISIBLE_MINIMUM
			else if (istype(src.glasses, /obj/item/clothing/glasses/truesight))
				src.sight = BLIND | SEE_MOBS
				src.see_invisible = SEE_INVISIBLE_OBSERVER
			else if (src.stat != 2)
				src.sight &= ~SEE_TURFS
				src.sight &= ~SEE_MOBS
				src.sight &= ~SEE_OBJS
				src.sight &= ~BLIND
				src.see_in_dark = 2
				src.see_invisible = SEE_INVISIBLE_LIVING

			if (src.client && src.client.eye != src)	sight |=  (SEE_TURFS | SEE_MOBS | SEE_OBJS)

			if (sleep_icon)		src.sleep_icon.icon_state = "sleep[sleeping ? "1" : "0"]"
			if (rest)			src.rest.icon_state = "rest[(weakened || lying || sleeping || paralysis) ? 1 : 0]"

			if(src.blind.icon_state == "black" && !blinded)	flick("blackfadeout",src.blind)
			else if(blind.icon_state == "blank" && blinded)	flick("blackfadein", src.blind)
			src.blind.icon_state = src.blinded ? "black" : "blank"
			if(src.client)	src.client.show_popup_menus = !(blinded && stat != 2)

			if (src.hp_bar)
				src.hp_bar.icon_state  = "[floor(src.health/5.5)]"
				if(src.health <= -100 || src.stat == 2)	src.hp_bar.icon_state = "DEAD"
			//sta_bar updated in proc/update_energy()

			if(src.pullin)	src.pullin.icon_state = "pull[src.pulling ? 1 : 0]"

			src.client.screen -= src.hud_used.blurry
			src.client.screen -= src.hud_used.druggy
			src.client.screen -= src.hud_used.vimpaired
			src.client.screen -= src.hud_used.alien_view
			src.client.screen -= src.hud_used.g_dither

			if ((src.blind && src.stat != 2))
				if ((src.blinded))
					src.blind.layer = 18
				else
					src.blind.layer = 0

					if ((src.disabilities & 1 && !istype(src.glasses, /obj/item/clothing/glasses)) || (src.health < 0 && src.health > -25) \
					|| (src.eye_blurry >= 20))
						src.client.screen += src.hud_used.vimpaired

					if (src.eye_blurry)
						src.client.screen += src.hud_used.blurry

					if (src.druggy)
						src.client.screen += src.hud_used.druggy

					if (istype(src.glasses, /obj/item/clothing/glasses/thermal) || istype(src.wear_mask, /obj/item/clothing/mask/noh/gas) \
					|| src.mutations & 32)
						src.hud_used.alien_view.icon_state = "thermal"
						src.hud_used.alien_view.layer = 18
						src.client.screen += src.hud_used.alien_view

					else if(src.glasses && src.glasses.icon_state == "nvg1")
						src.hud_used.alien_view.icon_state = "nvg"
						src.hud_used.alien_view.layer = 18
						src.client.screen += src.hud_used.alien_view

					else if(istype(src.glasses, /obj/item/clothing/glasses/truesight))
						src.hud_used.alien_view.icon_state = "static2"
						src.hud_used.alien_view.layer = BACKGROUND_LAYER
						src.client.screen += src.hud_used.alien_view

					if (isnoise(src.G))
						src.hud_used.alien_view.layer = BACKGROUND_LAYER
						src.hud_used.alien_view.icon_state = "static"
						src.hud_used.druggy.icon_state = "grain2"
						src.hud_used.druggy.alpha = 210

						src.client.screen += src.hud_used.alien_view
						src.client.screen += src.hud_used.druggy

					if (src.fix_dir && src.z > 1)	src.client.screen += src.hud_used.g_dither
			return 1

		check_if_buckled()
			if (src.buckled)
				src.lying = istype(src.buckled, /obj/stool/bed)
				if(src.lying)	src.drop_item()
				src.density = 1
				if(istype(src.buckled, /obj/stool/ceilingfan) && src.oxyloss > -185)	src.oxyloss += rand(10,40)
			else
				src.density = !src.lying
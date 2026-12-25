/obj/critter/
	name = "critter"
	icon = 'icons/obj/JB_objs.dmi'
	layer = 5.0
	density = 1
	anchored = 0
	var/alive = 1
	var/health = 10
	var/task = "thinking"
	var/aggressive = 0
	var/defensive = 0
	var/wanderer = 1
	var/opensdoors = 0
	var/frustration = 0
	var/last_found = null
	var/mob/target = null
	var/oldtarget_name = null
	var/target_lastloc = null
	var/attack = 0
	var/attacking = 0
	var/steps = 0
	var/seekrange = 7
	var/friend = null
	var/attacker = null
	var/attack_sound = "punch"
	var/damage = 3

	New()
		spawn(0) process()
		..()

	Bump(M as mob|obj)
		spawn(0)
			if ((istype(M, /obj/machinery/door)))
				var/obj/machinery/door/D = M
				if (src.opensdoors)
					D.open()
					src.frustration = 0
				else src.frustration ++
			else if ((istype(M, /mob/living/)) && (!src.anchored))
				src.loc = M:loc
				src.frustration = 0
			return
		return

	Bumped(atom/movable/M as mob|obj)
		spawn(0)
			var/turf/T = get_turf(src)
			if(M)	M.loc = T

	attackby(obj/item/weapon/W as obj, mob/living/user as mob)
		..()
		if (!src.alive)
			..()
			return
		var/DMG = W.force

		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			DMG += ceil(H.get_stat("POW")/rand(2,4))

		src.health -= DMG
		if (src.alive && src.health <= 0) src.CritterDeath()
		if (src.defensive)
			src.target = user
			src.oldtarget_name = user.name
			src.visible_message("\icon[src] <B>[src]</B> charges at [chaticon(user)]!")
			src.task = "chasing"

	attack_hand(var/mob/user as mob)
		..()
		if (!src.alive)
			..()
			return
		user.approach_animation(src)
		if (user.a_intent == "hurt")

			var/DMG = 5
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				DMG = rand(6, H.get_stat("POW")-rand(2,3))
			src.health -= DMG

			user.visible_message("[SRED][chaticon(user)] punches \icon[src] <B>[src]</B>![_S]")
			playsound(src.loc, "punch", 50, 1)
			if (src.alive && src.health <= 0) src.CritterDeath()
			if (src.defensive)
				src.target = user
				src.oldtarget_name = user.name
				src.visible_message("\icon[src] <B>[src]</B> charges at [chaticon(user)]!")
				src.task = "chasing"
		else
			user.visible_message("[SSEX][chaticon(user)] pets \icon[src] [src]![_S]")

	proc/process()
		set background = 1
		if (!src.alive) return
		check_health()
		switch(task)
			if("thinking")
				src.attack = 0
				src.target = null
				sleep(15)
				walk_to(src,0)
				if (src.aggressive) seek_target()
				if (src.wanderer && !src.target) src.task = "wandering"
			if("chasing")
				if (src.frustration >= 8)
					src.target = null
					src.last_found = world.time
					src.frustration = 0
					src.task = "thinking"
					walk_to(src,0)
				if (target)
					if (get_dist(src, src.target) <= 1 && src.target.z == z)
						var/mob/living/carbon/M = src.target
						CritterAttack(M)
						src.task = "attacking"
						src.anchored = 1
						src.target_lastloc = M.loc
					else
						var/turf/olddist = get_dist(src, src.target)
						walk_to(src, src.target,1,4)
						if ((get_dist(src, src.target)) >= (olddist))
							src.frustration++
						else
							src.frustration = 0
						sleep(5)
				else src.task = "thinking"
			if("attacking")
				if ( get_dist(src, src.target) > 1 || src.target:loc != src.target_lastloc || src.target.z != z)
					src.anchored = 0
					src.task = "chasing"
				else
					if (get_dist(src, src.target) <= 1)
						var/mob/living/carbon/M = src.target
						if (!src.attacking) CritterAttack(src.target)
						if (!src.aggressive)
							src.task = "thinking"
							src.target = null
							src.anchored = 0
							src.last_found = world.time
							src.frustration = 0
							src.attacking = 0
						else
							if(M!=null)
								if (M.health < 0)
									src.task = "thinking"
									src.target = null
									src.anchored = 0
									src.last_found = world.time
									src.frustration = 0
									src.attacking = 0
					else
						src.anchored = 0
						src.attacking = 0
						src.task = "chasing"
			if("wandering")
				patrol_step()
				sleep(10)
		spawn(8)
			process()
		return

	proc/patrol_step()
		var/moveto = locate(x + rand(-1,1), y + rand(-1, 1), z)
		if (istype(moveto, /turf/unsimulated/floor)) step_towards(src, moveto)
		if(src.aggressive) seek_target()
		steps += 1
		if (steps == rand(5,20)) src.task = "thinking"

	proc/seek_target()
		src.anchored = 0
		for (var/mob/living/carbon/C in view(src.seekrange,src))
			if (src.target)
				src.task = "chasing"
				break
			if ((C.name == src.oldtarget_name) && (world.time < src.last_found + 100)) continue
			if (C.health < 0) continue
			if (C.real_name == src.friend) continue
			if (istype(src,/obj/critter/bat) && C.mind && (C.mind.special_role in list("Dead Apostle","Ghoul")))	continue
			if (C.name == src.attacker) src.attack = 1
			src.attack = 1

			if (src.attack)
				src.target = C
				src.oldtarget_name = C.name
				src.visible_message("\icon[src] <b>[src]</b> charges at [chaticon(C)]!")
				src.task = "chasing"
				break
			else	continue

	proc/CritterAttack(mob/living/M)
		src.attacking = 1
		src.visible_message("[SRED]\icon[src] <B>[src]</B> bites [chaticon(M)]![_S]")
		playsound(src.loc, attack_sound, 60)

		var/organ = M.organs[ran_zone("head")]
		if (istype(organ, /datum/organ/external))
			var/datum/organ/external/temp = organ
			temp.take_damage(src.damage)

		if (ishuman(M))
			var/mob/living/carbon/human/H = M
			H.UpdateDamageIcon()

		M.updatehealth()

		src.approach_animation(M)
		spawn(20)	src.attacking = 0

	proc/check_health()
		if (src.health <= 0)
			src.CritterDeath()

	proc/CritterDeath()
		if (!src.alive) return
		src.icon_state += "_dead"
		src.alive = 0
		src.anchored = 0
		src.density = 0
		walk_to(src,0)
		src.visible_message("[SGRN]\icon[src] <B>[src]</B> dies![_S]")
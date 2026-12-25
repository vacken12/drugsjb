/obj/window
	name = "window"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "window"
	density = 1
	var/health = 15.0
	var/ini_dir = null
	var/state = 0
	anchored = 1.0
	flags = ON_BORDER

/obj/window/basic/desc = "Through it you can see clearly the world outside. It makes some of the bad feelings disappear."
/obj/window/basic/north/dir = NORTH
/obj/window/basic/east/dir  = EAST
/obj/window/basic/west/dir  = WEST
/obj/window/basic/south
	layer = 6.9
	dir = SOUTH

/obj/window/basic/northwest/dir = NORTHWEST
/obj/window/basic/northeast
	layer = 6.9
	dir = NORTHEAST
/obj/window/basic/southwest/dir = SOUTHWEST
/obj/window/basic/southeast/dir = SOUTHEAST

/obj/window/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(icon_state == "windowbroken")	return 1
	if(istype(mover, /obj/beam))	return 1
	if(dir in list(SOUTHWEST,SOUTHEAST,NORTHWEST,NORTHEAST))	return 0
	if(get_dir(loc, target) == dir)	return !density
	else	return 1

/obj/window/CheckExit(atom/movable/O as mob|obj, target as turf)
	if(istype(O, /obj/beam))	return 1
	if(get_dir(O.loc, target) == src.dir && density)	return 0
	return 1

/obj/window/proc/takeDamage(n as num)
	if (health > 200) return
	src.health = max(0, src.health - n)
	if(n >= 10)			shake_animation(src)
	else				weak_shake(src)
	return src.checkBreak()

/obj/window/proc/checkBreak()
	if (health > 200) return

	if (src.health <= 0 && icon_state == "window")
		new /obj/item/weapon/shard( src.loc )
		src.density = 0
		del(src)
		return 1
	return 0

/obj/window/hitby(AM as mob|obj)
	..()
	src.visible_message("[SRED][chaticon(src)] was hit by [chaticon(AM)].[_S]")
	if (health > 200) return
	var/tforce = (ismob(AM)) ? 40 : AM:throwforce
	playsound(src.loc, 'sound/effects/Glasshit.ogg', 100, 1)
	if (src.takeDamage(tforce))	return
	else if(!density)	step(AM, get_dir(AM, src))
	..()
	return

/obj/window/attack_hand(mob/user as mob)
	if (health > 200) return
	if (ishuman(user) && user.a_intent == "hurt" && health > 0 && health < 200)
		var/mob/living/carbon/human/H = user
		var/damage = floor(rand(0, H.get_stat("POW")/2))

		H.oxyloss += rand(0,2)
		user.approach_animation(src)
		playsound(src.loc, "punch", 85, 0)
		src.visible_message("[SRED]<B><I>BANG</I></B>[_S]")

		if (src.takeDamage(damage))
			var/hand = (H.hand) ? "l_hand" : "r_hand"
			if(H.organs[hand])
				var/datum/organ/external/dmg_hand = H.organs[hand]
				dmg_hand.take_damage(max(1,damage+25-H.get_stat("HT")))
				if(H.get_stat("HT") < 10) dmg_hand.bleed(10)
				H.UpdateDamageIcon()
				H.updatehealth()
			return
		return

	if (!src.overlays.len && src.icon_state == "window" && in_range(src, user) && ishuman(user) && !user.restrained() && !user.stat)
		user.approach_animation(src)
		src.visible_message("\icon[src] *knock knock*")
		playsound(src.loc, 'sound/jbsounds/window_knock.ogg', 65, 0)
		src.overlays += /obj/overlay/window_knock
		spawn(20)	src.overlays -= /obj/overlay/window_knock
	return

/obj/window/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if (health > 200 || health <= 0) return

	if(isgrab(W) && src.icon_state != "windowbroken")
		var/obj/item/weapon/grab/G = W
		if(G.attempt_face_slam())
			if(face_slam(G))
				shake_animation(src)
				src.takeDamage(rand(3,6))
			return

	playsound(src.loc, 'sound/effects/Glasshit.ogg', 75, 1)
	if (src.takeDamage(W.force))	return
	..()
	return


/obj/window/New(Loc,re=0)
	..()
	src.ini_dir = src.dir
	return

/obj/window/Del()
	density = 0

	if(icon_state == "window")
		playsound(src, "shatter", 70, 1)
		icon_state = "windowbroken"
		return
	..()

/obj/window/Move()
	..()
	src.dir = src.ini_dir
	return
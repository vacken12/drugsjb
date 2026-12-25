/mob/dead/observer
	icon = 'icons/mob/mob.dmi'
	icon_state = "ghost"
	layer = 4
	density = 0
	stat = 2
	canmove = 0
	blinded = 0
	anchored = 1	//  don't get pushed around
	alpha = 85
	var/mob/corpse = null	//	observer mode
	var/datum/hud/living/carbon/hud = null // hud
	var/global_ghost_ears = 1

/mob/dead/observer/New(mob/corpse)
	if (src.hud_used)	del(src.hud_used)
	src.hud_used = new/obj/hud( src )

	src.invisibility = INVISIBILITY_OBSERVER
	src.vis_flags = VIS_HIDE	//hiding from mirrors
	src.see_invisible = SEE_INVISIBLE_OBSERVER
	src.see_in_dark = 100
	src.verbs += /mob/dead/observer/proc/dead_tele

	if(corpse)
		if(ishuman(corpse))
			icon_state = null
			var/mob/living/carbon/human/H = corpse
			var/icon/i = icon(H.lying ? H.lying_icon : H.stand_icon)
			i.Blend(rgb(5, 5, 5), ICON_ADD)

			var/list/exclude = list("dmg_overlay","wet_overlay")
			for(var/A in H.overlays)	if(!(A:name in exclude))	i.Blend(icon(A:icon,A:icon_state),ICON_OVERLAY)

			if(H.lying)
				i = turn(i, -90)
				i.Shift(SOUTH, 1)
				i.Shift(WEST,  6)
			src.icon = i
			H.ghost = src

		src.corpse = corpse
		src.loc = get_turf(corpse.loc)
		src.real_name = corpse.real_name
		src.name = corpse.real_name
		src.verbs += /mob/dead/observer/proc/reenter_corpse
		if(locate(/mob/proc/parasite_hivemind) in corpse.verbs) src.verbs += /mob/proc/parasite_hivemind
		if(!src.mind && corpse.mind && corpse.mind.special_role == "Absorbed")
			mind = new
			mind.current = src
			mind.special_role = "Absorbed"

/mob/dead/observer/Move(NewLoc, direct)
	if (world.time < src.client.move_delay)	return
	if (src.client && client.eye != src)	return
	src.dir = direct
	src.client.move_delay = world.time + 2
	if(NewLoc)
		if(istype(NewLoc,/turf/unsimulated/void) || locate(/obj/landmark/block) in NewLoc)	return
		src.loc = NewLoc
		var/obj/landmark/warp/W = locate(/obj/landmark/warp) in NewLoc
		if(W)	W.HasEntered(src)
		if(src && src.loc && src.loc.loc && isarea(src.loc.loc))	src.loc.loc.Entered(src)
		return
	if((direct & NORTH) && src.y < world.maxy)	src.y++
	if((direct & SOUTH) && src.y > 1)			src.y--
	if((direct & EAST) && src.x < world.maxx)	src.x++
	if((direct & WEST) && src.x > 1)			src.x--

/mob/dead/observer/Login()
	..()
	if (!isturf(src.loc))
		src.client.eye = src.loc
		src.client.perspective = EYE_PERSPECTIVE
	return

/mob/dead/observer/Stat()
	..()
	statpanel("Status")

/mob/dead/observer/examine()
	return
	if(usr)	usr << src.desc

/mob/dead/observer/proc/reenter_corpse()
	set category = "Supernatural"
	set name = "Re-enter Corpse"

	if(!corpse)
		alert("You don't have a corpse!")
		return 0

	if(src.client)
		if(src.client.holder && src.client.holder.state == 2)
			var/rank = src.client.holder.rank
			src.client.clear_admin_verbs()
			src.client.holder.state = 1
			src.client.update_admins(rank)
		src.client.color = null
		src.client.mob = corpse
		del(src)
		return 1
	return 0

/mob/dead/observer/proc/dead_tele(var/area/A in world)
	set category = "Supernatural"
	set name = "Teleport"
	set desc = "Teleport"

	if((usr.stat != 2) || !isghost(usr))
		usr << "Not when you're not dead!"
		return

	if(A.name == "start area" || A.name == "Space" || A.name == "Outside" || A.name == "?")
		usr << "[SRED]A force holds you back as you vainly attempt exiting the school grounds.[_S]"
		return

	usr.loc = pick(get_area_turfs(A))

/mob/proc/ghostize()
	set name = "Ghost"
	set category = "Supernatural"
	if(src.client)
		var/mob/dead/observer/O = new/mob/dead/observer(src)
		O.loc = get_turf(src)
		src.client.mob = O
		O.reset_view(null)
	return

/mob/dead/observer/verb/jump_to_mob()
	set name = "Seek Soul"
	set category = "Supernatural"
	var/mob/tele_to
	var/list/options = list()

	for(var/mob/living/L in world)	if(L.real_name != "Boy A")	options.Add(L)
	if(options.len)	tele_to = input("Seek a soul.", "Souls", null, null) as null|anything in options
	else			src << "[SRED]You fail to muster up the angst.[_S]"

	if(tele_to)
		var/turf/T = get_turf(tele_to)
		if(T && isturf(T))	src.loc = T

/mob/dead/observer/verb/night_vision()
	set name = "Dark Vision"
	set category = "Supernatural"

	see_invisible = (see_invisible == SEE_INVISIBLE_OBSERVER_NOLIGHTING) ? SEE_INVISIBLE_OBSERVER : SEE_INVISIBLE_OBSERVER_NOLIGHTING
	src << "<FONT COLOR=\"#5C00E6\">You will now see [see_invisible == SEE_INVISIBLE_OBSERVER ? "" : "through "]the dark.</FONT>"
	if(client)	animate(client, color=(see_invisible == SEE_INVISIBLE_OBSERVER) ? null : list(0.2,0.05,0.05, 0.1,0.3,0.2, 0.1,0.1,0.4),\
	 time=10, easing = SINE_EASING)

/mob/dead/observer/verb/ghost_ears()
	set name = "Focus Hearing"
	set category = "Supernatural"

	src.global_ghost_ears = !src.global_ghost_ears
	src << "<FONT COLOR='#5C00E6'>You will now hear [global_ghost_ears ? "all the living's wails":"only the whispers of those nearby"].</FONT>"

/mob/dead/observer/verb/ghost_view()
	set name = "Focus Vision"
	set category = "Supernatural"

	if(src.sight & (SEE_TURFS | SEE_MOBS | SEE_OBJS))
		src.sight &= ~(SEE_TURFS | SEE_MOBS | SEE_OBJS)
		src << "<FONT COLOR='#5C00E6'>You narrow your vision.</FONT>"
	else
		src.sight |= (SEE_TURFS | SEE_MOBS | SEE_OBJS)
		src << "<FONT COLOR='#5C00E6'>You will now see beyond this plane's boundaries.</FONT>"

/client/var/dead_points = 0.0

/mob/dead/observer/Stat()
	..()
	statpanel("Status")
	if(client && client.dead_points)	stat(null, "Paranormal Capacity: [client.dead_points]")

/mob/dead/observer/Life()
	if(!client)	return
	src.update_camera()

	src.verbs += /mob/dead/observer/proc/ghost_enter_body
	src.verbs += /mob/dead/observer/proc/ghost_lights
	src.verbs += /mob/dead/observer/proc/ghost_lightswitch
	src.verbs += /mob/dead/observer/proc/ghost_mirror
	src.verbs += /mob/dead/observer/proc/ghost_tell
	src.verbs += /mob/dead/observer/proc/ghost_window
	src.verbs += /mob/dead/observer/proc/ghost_bloodwriting
	src.verbs += /mob/dead/observer/proc/ghost_sound
	src.verbs += /mob/dead/observer/proc/ghost_rattle
	src.verbs += /mob/dead/observer/proc/ghost_door
	src.verbs += /mob/dead/observer/proc/ghost_lock
	src.verbs += /mob/dead/observer/proc/ghost_knock
	if(client.dead_points < 20)	src.verbs -= /mob/dead/observer/proc/ghost_lights
	if(client.dead_points < 18)	src.verbs -= /mob/dead/observer/proc/ghost_enter_body
	if(client.dead_points < 12)	src.verbs -= /mob/dead/observer/proc/ghost_window
	if(client.dead_points < 12)	src.verbs -= /mob/dead/observer/proc/ghost_tell
	if(client.dead_points < 10)	src.verbs -= /mob/dead/observer/proc/ghost_mirror
	if(client.dead_points < 10)	src.verbs -= /mob/dead/observer/proc/ghost_lock
	if(client.dead_points < 8)	src.verbs -= /mob/dead/observer/proc/ghost_bloodwriting
	if(client.dead_points < 6)	src.verbs -= /mob/dead/observer/proc/ghost_lightswitch
	if(client.dead_points < 4)	src.verbs -= /mob/dead/observer/proc/ghost_sound
	if(client.dead_points < 2)
		src.verbs -= /mob/dead/observer/proc/ghost_rattle
		src.verbs -= /mob/dead/observer/proc/ghost_door

	src.client.screen.Add(src.hud_used.alien_view)
	if(prob(2) && !(src.sight & (SEE_TURFS | SEE_MOBS | SEE_OBJS)))
		flick("static2",src.hud_used.alien_view)
		src << 'sound/jbsounds/static.ogg'

	for(var/mob/living/carbon/human/H in view(1, src)) if(!H.stat && H.client && client.eye == src) H.denpa_up(0.001*client.dead_points, 0.2)

/mob/dead/observer/proc/ghost_sound()
	set name = "(4) Nearby Sound"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 4)	return

	var/inp = input("Select a sound to mimic.","Paranormal",null) as null|anything in list("Walking","Running","Conversation",\
	"Approaching Oni")
	if(!inp || src.last_special >= world.time)	return

	src.client.dead_points -= 4
	src.last_special = world.time + 160
	var/turf/T = get_turf(src)
	switch(inp)
		if("Walking")
			var/x = rand(3,6)
			for(var/i=0, i<x, i++)
				playsound(T, "footstep", 25, 0)
				sleep(rand(10,24))
		if("Running")
			var/x = rand(3,6)
			for(var/i=0, i<x, i++)
				playsound(T, "footstep", 80, 0)
				sleep(rand(6,14))
		if("Conversation")
			var/x = rand(2,6)
			for(var/i=0, i<x, i++)
				playsound(T, 'sound/jbsounds/talk.ogg', 20, 0)
				sleep(rand(2,6)*rand(7,9))
		if("Approaching Oni")	playsound(T, 'sound/ambience/cellar3.ogg', 65, 0)

/mob/dead/observer/proc/ghost_lightswitch()
	set name = "(6) Possess Lightswitch"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 6)	return

	var/obj/light_switch/LS = locate(/obj/light_switch) in src.loc
	if(LS)
		LS.attack_hand()
		src.client.dead_points -= 6
	else	src << "[SMAG]<I>A lightswitch is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_lights()
	set name = "(20) Explode Lights"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 20)	return

	for(var/obj/light/L in view(src.loc))	if(prob(95))	spawn(rand(0,12))	L.broken()
	src.client.dead_points -= 20

/mob/dead/observer/proc/ghost_door()
	set name = "(2) Possess Door"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 2)	return

	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in src.loc
	if(D)
		if (D.density)
			if(D.locked)
				src << "[SMAG]<I>The lock seems impossible to bend.</I>[_S]"
				return
			D.open()
		else
			D.close()
		src.client.dead_points -= 2
	else	src << "[SMAG]<I>A door is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_lock()
	set name = "(10) Lock Door"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 10)	return

	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in src.loc
	if(D)
		if(D.locked || D.password)
			src << "[SMAG]<I>This door is already locked.</I>[_S]"
			return
		if(D.density)	src << "[SMAG]<I>This door needs to be opened first.</I>[_S]"
		else
			D.close()
			src.client.dead_points -= 10
			spawn(rand(18,32))
				if(D.density)
					D.locked = 1
					if(!istype(D,/obj/machinery/door/unpowered/freezer))
						D.password = "JBHIGH"
						playsound(D.loc, 'sound/jbsounds/key1.ogg', 50, 0)
	else	src << "[SMAG]<I>A door is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_knock()
	set name = "(1) Knock Knock"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 1)	return

	var/obj/machinery/door/unpowered/D = locate(/obj/machinery/door/unpowered) in src.loc
	var/obj/window/basic/W = locate(/obj/window/basic) in src.loc
	var/obj/chalkboard/C = locate(/obj/chalkboard) in src.loc

	if(D)
		if(!D.overlays.len)
			src.client.dead_points -= 1
			D.visible_message("\icon[D] *knock knock*")
			playsound(D.loc, 'sound/jbsounds/door_knock.ogg', 65, 0)
			D.overlays += /obj/overlay/door_knock
			spawn(20)	D.overlays -= /obj/overlay/door_knock
	else if(W)
		if(!W.overlays.len)
			src.client.dead_points -= 1
			W.visible_message("\icon[W] *knock knock*")
			playsound(W.loc, 'sound/jbsounds/window_knock.ogg', 65, 0)
			W.overlays += /obj/overlay/window_knock
			spawn(20)	W.overlays -= /obj/overlay/window_knock
	else if(C)
		src.client.dead_points -= 1
		playsound(src.loc, 'sound/jbsounds/chalkboard_knock.ogg', 70, 0)
	else	src << "[SMAG]<I>I should try a door, window or blackboard.</I>[_S]"

/mob/dead/observer/proc/ghost_rattle(obj/target as obj in oview())
	set name = "(2) Rattle"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 2)	return

	if(target && target.pixel_x == 0 && target.pixel_y == 0)
		src.client.dead_points -= 2
		shake_animation(target)
		for(var/mob/M in viewers(target))	M << sound('sound/jbsounds/rattling.ogg', volume=25)

/mob/dead/observer/proc/ghost_enter_body()
	set name = "(18) Possess Student"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 18)	return

	var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in src.loc

	if(H)
		if(H == src.corpse)
			src << "[SMAG]<I>I have no reason to return to that vessel.</I>[_S]"
			return
		if(H.stat == 2)
			src << "[SMAG]<I>This student is useless.</I>[_S]"
			return
		if(H.client)
			src << "[SMAG]<I>This student is not petrified enough.</I>[_S]"
			return
		var/mob/O = src
		src << sound('sound/jbsounds/deathbell.ogg',volume=80)
		src.client.dead_points -= 18
		H.key  = src.key
		if(H.flash)	flick("roundstartB",H.flash)
		del(O)
		return
	else	src << "[SMAG]<I>A student is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_mirror()
	set name = "(10) Shatter Mirror"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 10)	return

	var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in src.loc
	var/obj/reflection/R = locate(/obj/reflection) in src.loc


	if(H)
		if(R)
			if(H.dir != NORTH)
				src << "[SMAG]<I>The student must be looking at their reflection.</I>[_S]"
				return
			if(H.stat == 2 || !H.client)
				src << "[SMAG]<I>This student is useless.</I>[_S]"
				return
			shake_animation(R.mirror)
			R.mirror.icon_state = "mirror_shattered"
			R.mirror.desc = "Or, it was."
			playsound(src.loc, 'sound/jbsounds/window_break.ogg', 60)
			H.denpa_up(0.25, 0.3)
			if(prob(5))	H.DEHUMANIZE_YOURSELF()
			else		H.denpa_surprise()
			H.visible_message("[SRED]<I>The mirror violently explodes!</I>[_S]")
			del(R)
			return
		else	src << "[SMAG]<I>The student must be looking at a mirror.</I>[_S]"
	else	src << "[SMAG]<I>A student is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_tell()
	set name = "(12) Communion"
	set category = "Supernatural"

	var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in src.loc

	if(!src.client)	return
	if(src.client.dead_points < 12)	return

	if(H)
		if(H.hall_cha < 0.175)
			src << "[SMAG]<I>[capitalize(he(H))] is not disturbed enough.</I>[_S]"
			return

		if(!H.client)
			src << "[SMAG]<I>[capitalize(he(H))] is completely out of it.</I>[_S]"
			return

		var/W = src.client.dead_points*4

		var/I = trim(input("What will you tell [H]?\nYou can only use [W] letters.\nUse them wisely.", "[H]'s mind", null) as text)

		if(I)
			if(length(I) > W)
				src << "[SMAG]<I>The message is too long.</I>[_S]"
				return

			if(!H.client)
				src << "[SMAG]<I>[capitalize(he(H))] is completely out of it.</I>[_S]"
				return

			for(var/name in humans)
				for(var/A in splittext(name, " "))
					if(findtext(I, A))
						src << "[SMAG]<I>I am prohibited from mentioning any names.</I>[_S]"
						return

			src.client.dead_points -= 12

			src << sound('sound/jbsounds/talk_ghost.ogg',volume=20)
			src << "[chaticon(H)] hears, \"<span class='game deadsay'>[I]</span>\""
			H << "<B>You hear a voice in your head... <I>[I]</I></B>"
			log_game("[src] ([src.ckey]) told [H] ([H.ckey]) \"[I]\" as a ghost")
	else	src << "[SMAG]<I>A student is necessary.</I>[_S]"


/mob/dead/observer/proc/ghost_window()
	set name = "(12) Shatter Window"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 12)	return

	var/obj/window/basic/W = locate(/obj/window/basic) in src.loc

	if(W)
		src.client.dead_points -= 12
		W.takeDamage(60)
	else	src << "[SMAG]<I>An intact window is necessary.</I>[_S]"

/mob/dead/observer/proc/ghost_bloodwriting()
	set name = "(8) Bloodwriting"
	set category = "Supernatural"

	if(!src.client)	return
	if(src.client.dead_points < 8)	return

	var/obj/decal/cleanable/blood/B = null

	for(var/obj/decal/cleanable/blood/B2 in view(1,src))	if(!istype(B, /obj/decal/cleanable/blood/tracks))	B = B2

	if(B && isturf(B.loc))
		if(B.name == "dried blood")
			src << "[SMAG]<I>The blood has dried and can no longer be used.</I>[_S]"
			return

		var/W = src.client.dead_points*3

		var/I = trim(input("You will leave the message underneath you.\nYou can only use [W] letters.\nUse them wisely.",\
			"Bloodwriting", null) as text)

		if(I)
			var/turf/T = get_turf(src.loc)

			if(length(I) > W)
				src << "[SMAG]<I>The message is too long.</I>[_S]"
				return

			if(istype(T,/turf/unsimulated/floor/pool) || (T.density && T.icon_state != "wall2") )
				src << "[SMAG]<I>This isn't a suitable surface to write on.</I>[_S]"
				return

			for(var/obj/O in T)
				if(!istype(O,/obj/item) && !istype(O,/obj/light) && !istype(O,/obj/stool/ceilingfan) && \
				!istype(O,/obj/wall_transparent) && !istype(O,/obj/window) && !istype(O,/obj/chalkboard) && \
				!istype(O,/obj/decal/basketballcourt) && !istype(O,/obj/decal/cleanable/blood/tracks))
					src << "[SMAG]<I>This isn't a suitable surface to write on.</I>[_S]"
					return

			src.client.dead_points -= 8

			var/obj/O = new/obj/decal/cleanable/bloodfx(T)
			O.name = "message in blood"
			O.desc = I
			O.tag = "[src.ckey]" + "[world.timeofday]"
			O.icon_state = "message"
			O.dir = pick(alldirs)
			O.layer = 3.5
			log_game("[src.ckey] wrote \"[I]\" as a ghost (X.Y.Z: [src.x].[src.y].[src.z])")
			playsound(O.loc, 'sound/jbsounds/blood_spill.ogg', 40)
			weak_shake(O)
	else	src << "[SMAG]<I>A blood puddle is necessary.</I>[_S]"

/mob/dead/observer/verb/abandon_mob()
	set name = "Respawn"

	if (!abandon_allowed)
		usr << "[SRED]You fail to muster up the angst.[_S]"
		return

	if ((src.stat != 2 || !( ticker )))
		usr << "[SBLU]<B>You must be dead to use this!</B>[_S]"
		return

	log_game("[usr.name]/[usr.key] used abandon mob.")

	usr << "[SBLU]<B>Please roleplay correctly!</B>[_S]"

	if(!src.client)
		log_game("[usr.key] AM failed due to disconnect.")
		return
	for(var/obj/screen/t in usr.client.screen)
		if (t.loc == null)
			del(t)
	if(!src.client)
		log_game("[usr.key] AM failed due to disconnect.")
		return

	var/mob/source = usr
	var/mob/new_player/M = new /mob/new_player()
	if(!src.client)
		log_game("[usr.key] AM failed due to disconnect.")
		del(M)
		return

	if(src.client && src.client.holder && (src.client.holder.state == 2))
		src.client.admin_play()
		return

	M.key = src.client.key
	M.Login()
	del(source)
	return

/mob/dead/verb/observe()
	set name = "Observe"
	set category = "Supernatural"
	var/is_admin = 0

	if (src.client.holder && src.client.holder.level >= 1 && ( src.client.holder.state == 2 || src.client.holder.level > 3 ))
		is_admin = 1
	else if (istype(src, /mob/new_player) || src.stat != 2)
		usr << "[SBLU]You must be observing to use this![_S]"
		return

	if (is_admin && src.stat == 2)	is_admin = 0
	var/list/creatures = getmobs()

	var/eye_name = input("Please, select a player!", "[is_admin ? "Admin " : ""]Observe", null, null) as null|anything in creatures

	if (eye_name)
		var/mob/eye = creatures[eye_name]
		if (is_admin)
			if (eye)
				src.reset_view(eye)
				client.adminobs = 1
				if(eye == src.client.mob)	client.adminobs = 0
			else
				src.reset_view(null)
				client.adminobs = 0
		else
			if (eye)	src.client.eye = eye
			else		src.client.eye = src.client.mob
	else	src.reset_view()

	if(src.client && src.client.eye != src)	src << "<span class='game deadsay'>Now observing [chaticon(src.client.eye)]. \
Choose <I>\"Cancel\"</I> to stop Observing.</span>"
	src.update_camera()

/mob/dead/proc/update_camera()
	if(client)
		src.alpha = 85
		for(var/A in client.screen)
			if(A != client.screen_text && !istype(A,/obj/overlay/logotype) && !istype(A,/obj/decal/fun_image))	client.screen.Remove(A)
		if(client.eye != src)
			src.loc = get_turf(client.eye)
			if(ismob(client.eye))
				src.alpha = 0
				if(src && src.loc && src.loc.loc && isarea(src.loc.loc))	src.loc.loc.Entered(src)

				var/mob/M = client.eye
				if(M.client) for(var/A in M.client.screen) if(!istype(A,/obj/decal/fun_image) && A != M.client.screen_text) client.screen += A

/mob/dead/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	return 1

/obj/hud/proc/ghost_hud()
	src.alien_view = new src.h_type( src )
	src.alien_view.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.alien_view.icon = 'icons/mob/screen1.dmi'
	src.alien_view.icon_state = "black"
	src.alien_view.layer = BACKGROUND_LAYER
	src.alien_view.mouse_opacity = 0
	return
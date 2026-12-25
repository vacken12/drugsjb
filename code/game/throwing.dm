/mob/living/carbon/proc/toggle_throw_mode()
	src.in_throw_mode ? throw_mode_off() :throw_mode_on()

/mob/living/carbon/proc/throw_mode_off()
	src.in_throw_mode = 0
	if(src.throw_icon)
		src.throw_icon.icon_state = "act_throw_off"
		src.throw_icon.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
		if(src.throw_icon.color)	animate(src.throw_icon, transform = null, color=null, time = 3, easing = SINE_EASING)

/mob/living/carbon/proc/throw_mode_on()
	src.in_throw_mode = 1
	if(src.throw_icon)
		src.throw_icon.icon_state = "act_throw_on"
		src.throw_icon.color = list(0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 0, 1,		0, 0, 0, 1, 0)
		if(src.throw_icon.color)	animate(src.throw_icon, transform = null, color=null, time = 3, easing = SINE_EASING)

/mob/living/carbon/proc/throw_item(atom/target)
	src.throw_mode_off()

	var/obj/item/item = src.equipped()

	if(usr.stat || target.type == /obj/screen || !item) return

	if(istype(item,/obj/item/weapon/twohanded/offhand))	item = item:OG

	if(istype(item,/obj/item/weapon/gun/black_key) && ishuman(src))
		var/obj/item/weapon/gun/black_key/BK = item
		var/mob/living/carbon/human/H = src
		if(H.get_stat("HEC") >= BK.HEC_req)
			BK.fire_at(target,src)
			return
	else if(istype(item,/obj/item/weapon/twohanded/chair) && ishuman(src))	src.stunned += rand(3,6)

	u_equip(item)
	if(src.client)	src.client.screen -= item
	item.loc = src.loc


	if (isgrab(item))	item = item:throw1()

	if(istype(item, /obj/item))
		var/obj/item/I = item
		I.dropped(src)
		I.thrower = src

	if (item)
		item.layer = initial(item.layer)
		src.visible_message("[SRED][chaticon(src)] has thrown [chaticon(item)].[_S]")
		src.approach_animation(target)
		playsound(src.loc, 'sound/jbsounds/throw.ogg', 50, 0)
		item.throw_at(target, item.throw_range, item.throw_speed)


/proc/get_cardinal_step_away(atom/start, atom/finish)
	var/dx = finish.x - start.x
	var/dy = finish.y - start.y
	if(abs(dy) > abs (dx))
		if(dy > 0)
			return get_step(start, SOUTH)
		else
			return get_step(start, NORTH)
	else
		if(dx > 0)
			return get_step(start, WEST)
		else
			return get_step(start, EAST)

/atom/movable/proc/hit_check()
	if(src.throwing)
		for(var/atom/A in get_turf(src))
			if(A == src) continue
			if(istype(A,/mob/living))
				if(A:lying) continue
				src.throw_impact(A)
				src.throwing = 0
			if(isobj(A))
				if((istype(A,/obj/table) || istype(A,/obj/container/classdesk) || istype(A,/obj/window/decoration)) && src.flags & 2) continue
				if(A.density)
					src.throw_impact(A)
					src.throwing = 0

/atom/proc/throw_impact(atom/hit_atom)
	if(istype(src,/atom/movable))
		var/atom/movable/AM = src
		AM.approach_animation(hit_atom)

	if(ismob(hit_atom))
		if(ishuman(hit_atom) && istype(src,/obj/item))
			var/obj/item/I = src
			var/mob/living/carbon/human/H = hit_atom

			var/roll = floor(((H.get_stat("HEC")/2) ** 2.2) + rand(1,H.get_stat("HEC")))
			var/bat_fail
			if( (locate(/obj/item/weapon/twohanded/bat) in H) && (locate(/obj/item/weapon/twohanded/offhand) in H) && I.w_class <= 4 )
				var/obj/item/BAT = locate(/obj/item/weapon/twohanded/bat) in H
				var/list/L = list()
				for(var/turf/T in view(7,T))	if(get_dir(H, T) == H.dir)	L.Add(T)
				if(prob(roll) && L.len)
					var/turf/T = pick(L)
					H.visible_message("[SGRN][chaticon(H)] deflects [chaticon(src)] with [chaticon(BAT)]![_S]")
					H.approach_animation(src)
					playsound(H.loc, 'sound/jbsounds/bat_deflect.ogg', 75, 0)
					I.throw_at(T, I.throw_range, I.throw_speed)
					return
				else bat_fail = 1

			if(H.in_throw_mode && !H.equipped())
				H.throw_mode_off()
				if(prob(roll))
					src.attack_hand(H)
					H.visible_message("[SBLU][chaticon(H)] catches [chaticon(src)] as it flies through the air![_S]")
					playsound(src.loc, 'sound/jbsounds/blade2.ogg', 75, 0)
					return
				else			H.visible_message("[SRED][chaticon(H)] tries to catch [chaticon(src)], but fails![_S]")
			else if(bat_fail)	H.visible_message("[SRED][chaticon(H)] tries to bat [chaticon(src)], but fails![_S]")
			else				H.visible_message("[SRED][chaticon(hit_atom)] has been hit by [chaticon(src)].[_S]")

			var/O = (I.thrower && I.thrower.zone_sel) ? I.thrower.zone_sel.selecting : "chest"
			var/organ = H.organs[ran_zone(O)]

			if (istype(organ, /datum/organ/external))
				var/datum/organ/external/temp = organ
				temp.take_damage(I.throwforce, 0, I.attack_type, (I.throwforce<10) )
				H.UpdateDamageIcon()
				H.updatehealth()

	else if(isobj(hit_atom))
		var/obj/O = hit_atom
		if(!O.anchored) step(O, src.dir)
		O.hitby(src)

	else if(isturf(hit_atom))
		var/turf/T = hit_atom
		if(T.density)	spawn(2) step(src, turn(src.dir, 180))

/atom/movable/Bump(atom/O)
	if(src.throwing)
		src.throw_impact(O)
		src.throwing = 0
	..()

/atom/movable/proc/throw_at(atom/target, range, speed)
	//use a modified version of Bresenham's algorithm to get from the atom's current position to that of the target
	src.throwing = 1

	var/dist_x = abs(target.x - src.x)
	var/dist_y = abs(target.y - src.y)

	var/dx
	if (target.x > src.x)
		dx = EAST
	else
		dx = WEST

	var/dy
	if (target.y > src.y)
		dy = NORTH
	else
		dy = SOUTH
	var/dist_travelled = 0
	var/dist_since_sleep = 0
	if(dist_x > dist_y)
		var/error = dist_x/2 - dist_y
		while (((((src.x < target.x && dx == EAST) || (src.x > target.x && dx == WEST)) && dist_travelled < range)) && \
		src.throwing && istype(src.loc, /turf))
			if(error < 0)
				var/atom/step = get_step(src, dy)
				if(!step) // going off the edge of the map makes get_step return null, don't let things go off the edge
					break
				src.Move(step)
				hit_check()
				error += dist_x
				dist_travelled++
				dist_since_sleep++
				if(dist_since_sleep >= speed)
					dist_since_sleep = 0
					sleep(1)
			else
				var/atom/step = get_step(src, dx)
				if(!step) // going off the edge of the map makes get_step return null, don't let things go off the edge
					break
				src.Move(step)
				hit_check()
				error -= dist_y
				dist_travelled++
				dist_since_sleep++
				if(dist_since_sleep >= speed)
					dist_since_sleep = 0
					sleep(1)
	else
		var/error = dist_y/2 - dist_x
		while (((((src.y < target.y && dy == NORTH) || (src.y > target.y && dy == SOUTH)) && dist_travelled < range)) && \
		src.throwing && istype(src.loc, /turf))
			if(error < 0)
				var/atom/step = get_step(src, dx)
				if(!step) // going off the edge of the map makes get_step return null, don't let things go off the edge
					break
				src.Move(step)
				hit_check()
				error += dist_y
				dist_travelled++
				dist_since_sleep++
				if(dist_since_sleep >= speed)
					dist_since_sleep = 0
					sleep(1)
			else
				var/atom/step = get_step(src, dy)
				if(!step) // going off the edge of the map makes get_step return null, don't let things go off the edge
					break
				src.Move(step)
				hit_check()
				error -= dist_x
				dist_travelled++
				dist_since_sleep++
				if(dist_since_sleep >= speed)
					dist_since_sleep = 0
					sleep(1)

	//done throwing, either because it hit something or it finished moving
	src.throwing = 0
	var/sound = "land"
	if(istype(src,/mob/living))
		if(range == 1 && speed == 1)	sound = null
		else	sound = "slam"
	if(istype(src,/obj/item))
		var/obj/item/I = src
		if(I.dropsound)	sound = pick(I.dropsound)
	playsound(src.loc, sound, 50, 0)
	var/obj/F = ((locate(/obj/landmark/fall) in src.loc) || (locate(/obj/landmark/warp) in src.loc))
	if(F)	F.HasEntered(src)
	if(isobj(src)) src:throw_impact(get_turf(src))
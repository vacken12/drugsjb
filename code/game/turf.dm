atom/proc/CanPass(atom/movable/mover, turf/target, height=1.5, air_group = 0)
	return (!density || !height || air_group)

turf
	CanPass(atom/movable/mover, turf/target, height=1.5,air_group=0)
		if(!target) return 0

		if(istype(mover)) // turf/Enter(...) will perform more advanced checks
			return !density

		else // Now, doing more detailed checks for air movement and air group formation
			if(target.blocks_air||blocks_air)
				return 0

			for(var/obj/obstacle in src)
				if(!obstacle.CanPass(mover, target, height, air_group))
					return 0
			for(var/obj/obstacle in target)
				if(!obstacle.CanPass(mover, src, height, air_group))
					return 0

			return 1


/turf/New()
	if(!dynamic_lighting)	lighting_clear_overlays()
	..()
	for(var/atom/movable/AM as mob|obj in src)
		spawn( 0 )
			src.Entered(AM)
			return
	return

/turf/Enter(atom/movable/mover as mob|obj, atom/forget as mob|obj|turf|area)
	if (!mover || !isturf(mover.loc))
		return 1


	//First, check objects to block exit that are not on the border
	for(var/obj/obstacle in mover.loc)
		if((obstacle.flags & ~ON_BORDER) && (mover != obstacle) && (forget != obstacle))
			if(!obstacle.CheckExit(mover, src))
				mover.Bump(obstacle, 1)
				return 0

	//Now, check objects to block exit that are on the border
	for(var/obj/border_obstacle in mover.loc)
		if((border_obstacle.flags & ON_BORDER) && (mover != border_obstacle) && (forget != border_obstacle))
			if(!border_obstacle.CheckExit(mover, src))
				mover.Bump(border_obstacle, 1)
				return 0

	//Next, check objects to block entry that are on the border
	for(var/obj/border_obstacle in src)
		if(border_obstacle.flags & ON_BORDER)
			if(!border_obstacle.CanPass(mover, mover.loc, 1, 0) && (forget != border_obstacle))
				mover.Bump(border_obstacle, 1)
				return 0

	//Then, check the turf itself
	if (!src.CanPass(mover, src))
		mover.Bump(src, 1)
		return 0

	//Finally, check objects/mobs to block entry that are not on the border
	for(var/atom/movable/obstacle in src)
		if(obstacle.flags & ~ON_BORDER)
			if(!obstacle.CanPass(mover, mover.loc, 1, 0) && (forget != obstacle))
				mover.Bump(obstacle, 1)
				return 0
	return 1 //Nothing found to block so return success!


/turf/Entered(atom/movable/M as mob|obj)
	..()
	for(var/atom/A as mob|obj|turf|area in src)
		spawn( 0 )
			if ((A && M))	A.HasEntered(M, 1)
			return
	return

/turf/unsimulated/Entered(atom/A, atom/OL)
	if (ishuman(A))
		var/mob/living/carbon/human/M = A
		if(M.lying && M.loc == src)
			for(var/atom/X as mob|obj|turf|area in src)	if (X && M)	X.HasEntered(M, 1)
			return

		M.footstep++

		if(M.m_intent == "run")	M.update_energy(rand(-2,-1))

		if(M.footstep >= 4 && !M.disguised_as_kumakuro())
			var/volume = (M.m_intent == "run") ? 80 : 25
			var/soundin = "footstep"
			if(istype(src, /turf/unsimulated/floor/grass))	soundin = "footstep_grass"
			if(istype(src, /turf/unsimulated/floor/pool))	soundin = 'sound/jbsounds/pool_move.ogg'
			M.footstep = 0
			if(M.l_shoe || M.r_shoe || istype(src,/turf/unsimulated/floor/pool))	playsound(M.loc, soundin, volume, 0)

		if((istype(M.equipped(),/obj/item/weapon/twohanded/broom)))
			var/list/sweeped = list()
			for(var/mob/living/carbon/human/H in src)	if (H.lying || H.stunned) sweeped += H
			for(var/obj/item/I in src)	if(!I.anchored)	sweeped += I
			for(var/atom/movable/X in sweeped)	step(X,M.dir)

		if(energy_percentage(M) <= 5 && M.m_intent == "run")
			M.m_intent = "walk"
			M.hud_used.move_intent.icon_state = "walking"
			M << "[SMAG]I'm too tired to keep [(istype(src,/turf/unsimulated/floor/pool)) ? "swimming" : "running"]![_S]"

		if(istype(src,/turf/unsimulated/floor/pool))	return

		if(istype(M.trousers,/obj/item/clothing/bottom/blacktrousers) && !M.belt && prob(30))
			M.visible_message("[SRED][chaticon(M)] falls as [his(M)] pants drop to his ankles![_S]","[SMAG]<I>MY PANTS! Damnit!</I>[_S]")
			if(prob(30))	M << "[SMAG]I guess this is what they call getting caught with your pants down![_S]"
			M.drop_from_slot(M.trousers)
			M.Weaken(6)
			playsound(M.loc, "slam", 50, 1)


		var/bloodcolor=""
		if(M.track_blood)
			bloodcolor=M.feet_blood_color
			M.track_blood--
		if (bloodcolor)
			src.AddTracks(/obj/decal/cleanable/blood/tracks/footprints,M.dir,0,bloodcolor)
			var/turf/from = get_step(M,reverse_direction(M.dir))
			if(istype(from) && from)	from.AddTracks(/obj/decal/cleanable/blood/tracks/footprints,0,M.dir,bloodcolor)

		switch (src.wet)
			if(1)
				if (M.m_intent == "run")
					M.pulling = null
					step(M, M.dir)
					M << "[SBLU]You slipped on the wet floor![_S]"
					playsound(src.loc, 'sound/effects/slip.ogg', 50, 1, -3)
					M.Weaken(5)
				else	return
	..()
	spawn(1)
		if(ishuman(A) && A.z != src.z)
			var/mob/living/carbon/human/H = A
			H.update_energy(rand(-20,-10)*(H.m_intent=="run"?1.75:1) )
	if(src.shown_by.len && A)	for(var/atom/AT in src.shown_by)	AT.dir = A.dir

/turf/unsimulated/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if(locate(/obj/landmark/fall) in src)	return
	if(istype(W,/obj/item/weapon/twohanded/mop) && !W.force)	return
	..()
	spawn(3)
		if(W && W.force && (W.attack_type in list("BLADE","CUT","BLUNT")))
			if( !src ) return
			if( density && icon_state != "wall2" )	return
			var/list/P = params2list(params)
			if((!density && (locate(/obj/wall_divider) in src)) && text2num(P["icon-y"]) >= 20)	return
			var/image/I = image('icons/obj/JB_objs.dmi',W.attack_type)
			var/X = 6
			var/Y = 4

			switch(W.attack_type)
				if("CUT")	Y = 6
				if("BLUNT")
					X = 8
					Y = 7

			I.name = "stain"
			I.pixel_x = text2num(P["icon-x"]) - X
			I.pixel_y = text2num(P["icon-y"]) - Y
			I.layer = (density) ? 2.02 : 2.001
			src.overlays += I
	return

/turf/unsimulated/floor/attack_hand(var/mob/user as mob)
	if (!user.canmove || user.restrained() || !user.pulling)				return
	if (user.pulling.anchored)												return
	if (user.pulling.loc != user.loc && get_dist(user, user.pulling) > 1)	return
	if (ismob(user.pulling))
		var/mob/M = user.pulling
		var/mob/t = M.pulling
		M.pulling = null
		step(user.pulling, get_dir(user.pulling.loc, src))
		M.pulling = t
	else
		step(user.pulling, get_dir(user.pulling.loc, src))
	return
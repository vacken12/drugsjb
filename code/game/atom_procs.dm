/atom/proc/MouseDrop_T()
	return

/atom/proc/attack_hand(mob/user as mob)
	return

/atom/proc/hand_h(mob/user as mob)
	return

/atom/proc/hitby(atom/movable/AM as mob|obj)
	return

/atom/proc/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if (isgrab(W))
		var/obj/item/weapon/grab/G = W
		if(isturf(src) && !istype(src,/turf/unsimulated/floor/pool) && !istype(src,/turf/unsimulated/void) && G.attempt_face_slam())
			return face_slam(G)
		return
	src.atk_anim(W, params)
	src.visible_message("[SRED][chaticon(src)] has been hit by [chaticon(user)] with [chaticon(W)].[_S]")
	if (W.hitsound.len)	playsound(src, pick(W.hitsound), 50)
	user.approach_animation(src)
	if(user.client)	user.client.approach(x < user.x, y > user.y)
	return

/atom/proc/add_blood(mob/living/carbon/human/M as mob)
	if (!( ishuman(M) ))	return 0
	if (!( src.flags ) & 256)						return
	if (!( src.blood_DNA ))
		if (istype(src, /obj/item))
			var/obj/item/source2 = src
			source2.icon_old = src.icon
			var/icon/I = new /icon(src.icon, src.icon_state)
			I.Blend(new /icon(blood_icon_file, "thisisfuckingstupid"),ICON_ADD)
			I.Blend(new /icon(blood_icon_file, "itemblood"),ICON_MULTIPLY)
			var/image/I2 = image(I)
			I2.appearance_flags = RESET_COLOR
			I2.name = "blood_overlay"
			blood_DNA += "| added [world.timeofday] |"
			src.overlays.Add(I2)
		else if (istype(src, /turf))
			for(var/obj/decal/cleanable/blood/C in src)
				if(!istype(C,/obj/decal/cleanable/blood/tracks))	return
			var/obj/decal/cleanable/blood/this = new /obj/decal/cleanable/blood(src)
			blood_DNA += "| added [world.timeofday] |"
			playsound(src, 'sound/jbsounds/blood_spill.ogg', 60)
			if(this)
				weak_shake(this)
		else if (ishuman(src))
			blood_DNA += "| added [world.timeofday] |"
		else
			return
	else
		blood_DNA += "| added [world.timeofday] |"
	return

/atom/proc/clean_blood()

	if (!( src.flags ) & 256)
		return
	if ( src.blood_DNA )
		if (istype (src, /obj/item))
			blood_DNA = null
			for(var/I in src.overlays)	if(I:name == "blood_overlay")	src.overlays.Remove(I)
		else if (istype(src, /turf))
			for(var/obj/decal/cleanable/blood/B in src)
				del(B)
	return

/atom/MouseDrop(atom/over_object as mob|obj|turf|area)
	spawn( 0 )
		if (istype(over_object, /atom))
			over_object.MouseDrop_T(src, usr)
		return
	..()
	return

/atom/Click(location,control,params)
	/* ANIME HIGH HOTKEYS */
	if(params)
		var/list/P = params2list(params)

		if(("alt" in P))
			AltClick()
			return

		if(("shift" in P))
			examine()
			return

		if(("ctrl" in P))
			if(istype(src,/atom/movable))
				var/atom/movable/AM = src
				if(get_dist(usr, src) > 1 || usr == src)	return
				AM.pull()
			return

	return DblClick(location,control,params)

/atom/DblClick(location,control,params)
	if (world.time <= usr:lastDblClick+2)	return
	else									usr:lastDblClick = world.time

	// ------- DIR CHANGING WHEN CLICKING ------
	if( src.x && src.y && usr.x && usr.y && !usr.buckled && !usr.lying && !istype(usr, /mob/ao_oni))
		var/dx = src.x - usr.x
		var/dy = src.y - usr.y

		var/D
		if(dy || dx)
			if(abs(dx) < abs(dy))
				if(dy > 0)			D = NORTH
				else				D = SOUTH
			else
				if(dx > 0)			D = EAST
				else				D = WEST
		else
			if(pixel_y > 16)		D = NORTH
			else if(pixel_y < -16)	D = SOUTH
			else if(pixel_x > 16)	D = EAST
			else if(pixel_x < -16)	D = WEST
		if(D)	usr.change_dir(D)

	..()


	if(usr.in_throw_mode)
		return usr:throw_item(src)

	var/obj/item/W = usr.equipped()

	if(istype(W, /obj/item/weapon/twohanded/offhand))	W = usr.other_equipped()

	if (W == src && usr.stat == 0)
		spawn (0)	W.attack_self(usr)
		return

	if (((usr.paralysis || usr.stunned || usr.weakened) || usr.stat != 0))	return

	if(!(src in usr.contents) \
	&& !istype(src.loc, /obj/item/weapon/storage/pocket) \
	&& ((!isturf(src) && !isturf(src.loc) && src.loc && !isturf(src.loc.loc)) || !isturf(usr.loc)) \
	&& src.loc != usr.loc \
	&& !istype(src, /obj/screen) \
	&& !usr.contents.Find(src.loc)) return

	var/t5 = in_range(src, usr) || src.loc == usr

	if (istype(src, /datum/organ) && src in usr.contents)	return

	if (((t5 || (W && (W.flags & 16))) && !( istype(src, /obj/screen) )))
		if (usr.next_move < world.time)
			if(ishuman(usr) && ( (isturf(src) && !(locate(/obj/item/weapon/grab) in usr) ) || istype(src, /obj/decal) ) )
				var/mob/living/carbon/human/H = usr
				if(H.fix_dir)	return
			usr.prev_move = usr.next_move
			usr.next_move = world.time + 10
		else
			return
		if ((src.loc && (get_dist(src, usr) < 2 || src.loc == usr.loc)))
			var/direct = get_dir(usr, src)
			var/obj/item/weapon/dummy/D = new /obj/item/weapon/dummy( usr.loc )
			var/ok = 0
			if ( (direct - 1) & direct)
				var/turf/Step_1
				var/turf/Step_2
				switch(direct)
					if(5.0)
						Step_1 = get_step(usr, NORTH)
						Step_2 = get_step(usr, EAST)

					if(6.0)
						Step_1 = get_step(usr, SOUTH)
						Step_2 = get_step(usr, EAST)

					if(9.0)
						Step_1 = get_step(usr, NORTH)
						Step_2 = get_step(usr, WEST)

					if(10.0)
						Step_1 = get_step(usr, SOUTH)
						Step_2 = get_step(usr, WEST)

					else
				if(Step_1 && Step_2)
					var/check_1 = 0
					var/check_2 = 0
					if(step_to(D, Step_1))
						check_1 = 1
						for(var/obj/border_obstacle in Step_1)
							if(border_obstacle.flags & ON_BORDER)
								if(!border_obstacle.CheckExit(D, src))
									check_1 = 0
						for(var/obj/border_obstacle in get_turf(src))
							if((border_obstacle.flags & ON_BORDER) && (src != border_obstacle))
								if(!border_obstacle.CanPass(D, D.loc, 1, 0))
									check_1 = 0

					D.loc = usr.loc
					if(step_to(D, Step_2))
						check_2 = 1

						for(var/obj/border_obstacle in Step_2)
							if(border_obstacle.flags & ON_BORDER)
								if(!border_obstacle.CheckExit(D, src))
									check_2 = 0
						for(var/obj/border_obstacle in get_turf(src))
							if((border_obstacle.flags & ON_BORDER) && (src != border_obstacle))
								if(!border_obstacle.CanPass(D, D.loc, 1, 0))
									check_2 = 0
					if(check_1 || check_2)
						ok = 1
			else
				if(loc == usr.loc)
					ok = 1
				else
					ok = 1

					//Now, check objects to block exit that are on the border
					for(var/obj/border_obstacle in usr.loc)
						if(border_obstacle.flags & ON_BORDER)
							if(!border_obstacle.CheckExit(D, src))
								ok = 0

					//Next, check objects to block entry that are on the border
					for(var/obj/border_obstacle in get_turf(src))
						if((border_obstacle.flags & ON_BORDER) && (src != border_obstacle))
							if(!border_obstacle.CanPass(D, D.loc, 1, 0))
								ok = 0

			del(D)
			if (!( ok ))

				return 0

		if (!( usr.restrained() ))
			if (W)
				if (t5)
					var/atom/X = src
					if( (istype(X,/obj/window) || istype(X,/obj/decal/curtains) || istype(X,/obj/decal/bush)) && isturf(X.loc))
						var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in X.loc
						if(H)	X = H
					X.attackby(W, usr, params)

				if (W)	W.afterattack(src, usr, (t5 ? 1 : 0))
			else if (ishuman(usr))
				var/mob/living/carbon/human/H = usr
				if(H.mind && H.mind.special_role == "Ghoul")
					if(ishuman(src))
						var/mob/living/carbon/human/H2 = src
						if(H2.mind && H2.mind.special_role == "Dead Apostle")	return
					else
						H << "[SMAG]Braaaaaains....[_S]"
						return
				if((H.hand && !H.organs["l_hand"]) || (!H.hand && !H.organs["r_hand"]))
					if(H.p_blade && H.p_blade.hand == H.hand)
						src.attackby(H.p_blade, H, params)
						H.p_blade.loc = H
						return
					H << "[SMAG]That hand is useless![_S]"
					return
				src.attack_hand(usr, usr.hand)
			else if(istype(usr,/mob/ao_oni) && !isturf(src) && usr.invisibility != INVISIBILITY_AO_ONI)	src.attack_ao_oni(usr)
		else if (ishuman(usr))	src.hand_h(usr, usr.hand)

	else
		if (istype(src, /obj/screen))
			usr.prev_move = usr.next_move
			if (usr.next_move < world.time)
				usr.next_move = world.time + 10
			else
				return
			if (!( usr.restrained() ))
				if ((W && !( istype(src, /obj/screen) )))
					src.attackby(W, usr)

					if (W)
						W.afterattack(src, usr)
				else
					if (ishuman(usr))
						var/mob/living/carbon/human/H = usr
						if(H.hands.dir == SOUTH && !H.organs["l_hand"] || H.hands.dir == NORTH && !H.organs["r_hand"])
							H << "[SMAG]That hand is useless![_S]"
							return
						src.attack_hand(usr, usr.hand)
			else
				if (ishuman(usr))
					src.hand_h(usr, usr.hand)
	return

/atom/proc/AltClick()
	if(ishuman(usr) && ishuman(src) && usr != src)
		var/mob/living/carbon/human/H = src
		H.Given(usr)
	else if(istype(loc,/turf))	loc.AltClick()
	else return

/mob/living/carbon/human/proc/Given(mob/living/carbon/human/G)
	var/obj/item/I = G.equipped()
	var/mob_dir = src.dir
	var/swap_hands = 0

	if (isgrab(I) || istype(I,/obj/item/weapon/armblade))	return
	if (!in_range(src, G) || stat || G.stat || lying || G.lying || !G.client || stunned || G.stunned)	return

	if (!I)
		G << "[SMAG]There's nothing in that hand.[_S]"
		return

	if (src.l_hand && src.r_hand)
		G << "[SMAG][chaticon(src)]'s hands are full.[_S]"
		return

	if ((src.hand && src.l_hand) || (!src.hand && src.r_hand))	swap_hands = 1

	if(G && I)
		G.drop_from_slot(I)
		G.friendly_approach(src)
		usr = src
		if (swap_hands)	src.swap_hand()
		I.DblClick(usr)
		if (swap_hands)	src.swap_hand()
		src.change_dir(mob_dir)
		G.visible_message((I.loc == src) ? "[SGRN][chaticon(G)] gives [chaticon(src)] [I].[_S]" : \
		"[SBLU][chaticon(G)] tries giving [chaticon(src)] [I], but fails.[_S]")

/turf/AltClick()
	if(!usr)	return
	if( (usr.stat && !isghost(usr)) || (usr.blinded) )	return
	if(usr.listed_turf == src)	usr.listed_turf = null
	else
		usr.listed_turf = src
		if(usr.client && !(get_dist(src,usr) > 1))	usr.client.statpanel = "[src.name]"

/atom/proc/set_pix_x_y(px, py)
	if(!src)	return 0
	src.pixel_x = px
	src.pixel_y = py

/atom/movable/proc/pixOffset(params, mob/user, bX = 0, bY = 0, clamp = TRUE)
	if(anchored || !params || (user && (!in_range(src, user) || user.stunned || usr.paralysis)) )	return 0

	var/list/params_list = params2list(params)
	if(!clamp) set_pix_x_y(bX + text2num(params_list["icon-x"]) - 16, bY + text2num(params_list["icon-y"]) - 16)
	else set_pix_x_y(clamp(bX + text2num(params_list["icon-x"]) - 16, -16, 16), clamp(bY + text2num(params_list["icon-y"]) - 16, -16, 16))
	return 1

/atom/proc/atk_anim(obj/item/weapon/W as obj, params)
	if (src && W && W.force && ( W.attack_type in list("BLADE", "CUT","BLUNT") ))
		var/image/atk_image = image(null, src)
		var/params_list = params2list(params)
		var/P_X = (W.attack_type == "BLADE") ? 14 : 16
		var/P_Y = (W.attack_type == "BLADE") ? 10 : 12
		atk_image.layer = 6.95
		atk_image.pixel_x = text2num(params_list["icon-x"]) - P_X
		atk_image.pixel_y = text2num(params_list["icon-y"]) - P_Y
		flick(icon('icons/obj/JB_objs.dmi', "[W.attack_type]ATK"), atk_image)
		for (var/mob/O in viewers(src))	O << atk_image
		spawn(5) del(atk_image)

/atom/proc/face_slam(var/obj/item/weapon/grab/G)
	if(!G || istype(src,/turf/unsimulated/floor/pool))	return

	var/mob/living/carbon/human/V = G.affecting

	if(get_dist(G.affecting,src) > 1)
		G.assailant << "[SMAG][capitalize(he(V))]'s too far from [chaticon(src)]![_S]"
		return

	if(istype(src,/turf/unsimulated/floor) && !src.density && !G.affecting.lying)
		G.assailant << "[SMAG][capitalize(his(V))] face is too far from [chaticon(src)]![_S]"
		return

	if(G.state < 2)
		G.assailant << "[SMAG]I need a tighter grip to slam [his(V)] face![_S]"
		return

	var/datum/organ/external/temp = V.organs["head"]
	var/damage = rand(4,9) - floor(rand(1,V.get_stat("HT")) / 3.5)
	temp.take_damage(damage)
	V.visible_message("[SRED][chaticon(G.assailant)] slams [chaticon(V)]'s face on [chaticon(src)]![_S]")
	playsound(V.loc, "slam", 65)
	if(V.weakened < 2)	V.Weaken(floor(damage/2))
	V.UpdateDamageIcon()
	V.updatehealth()
	shake_animation(V)
	return 1
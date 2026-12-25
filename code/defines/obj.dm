/obj/animate_movement = 2

/obj/admins
	name = "admins"
	var/rank = null
	var/owner = null
	var/state = 1
	//state = 1 for playing : default
	//state = 2 for observing

/obj/beam
	name = "beam"
	var/atom/shot_at

/obj/beam/a_laser
	name = "a laser"
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "laser"
	density = 1
	var/yo = null
	var/xo = null
	var/current = null
	var/life = 50.0
	var/target_limb = "chest"
	anchored = 1.0
	flags = TABLEPASS

/obj/beam/a_laser/proc/process()
	if ((!( src.current ) || src.loc == src.current))
		src.current = locate(min(max(src.x + src.xo, 1), world.maxx), min(max(src.y + src.yo, 1), world.maxy), src.z)
	if ((src.x == 1 || src.x == world.maxx || src.y == 1 || src.y == world.maxy))
		del(src)
		return
	step_towards(src, src.current)
	for(var/mob/M in src.loc)	if(M == shot_at)	src.Bump(M)
	src.life--
	if (src.life <= 0)
		del(src)
		return

	if(istype(src,/obj/beam/a_laser/bullet))
		var/obj/window/W = (locate(/obj/window) in loc)
		if(W)
			W.takeDamage(500)
			playsound(W.loc, 'sound/jbsounds/bullet_glass.ogg', 100, 0)

	spawn(1)
		src.process()
		return
	return

/obj/equip_e
	name = "equip e"
	var/mob/source = null
	var/s_loc = null
	var/t_loc = null
	var/obj/item/item = null
	var/place = null

/obj/equip_e/human
	name = "human"
	var/mob/living/carbon/human/target = null

/obj/hud
	name = "hud"
	var/mob/mymob = null
	var/list/adding = null
	var/list/other = null
	var/list/mov_int = null
	var/obj/screen/druggy = null
	var/vimpaired = null
	var/obj/screen/alien_view = null
	var/obj/screen/g_dither = null
	var/obj/screen/blurry = null
	var/list/darkMask = null

	var/h_type = /obj/screen

/obj/landmark
	name = "landmark"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x2"
	anchored = 1.0

/obj/list_container
	name = "list container"

/obj/list_container/mobl
	name = "mobl"
	var/master = null

	var/list/container = list(  )

/obj/overlay
	name = "overlay"
	mouse_opacity = 0

/obj/screen
	name = "screen"
	icon = 'icons/mob/screen1.dmi'
	layer = 20.0
	appearance_flags = NO_CLIENT_COLOR
	var/id = 0.0
	var/obj/master
	var/hover_color

/obj/screen/storage/Click(location, control,params)
	if (src.master && usr && !usr.stat && ishuman(usr))
		var/list/PL = params2list(params)
		var/icon_x = text2num(PL["icon-x"])
		var/icon_y = text2num(PL["icon-y"])
		var/num
		if (icon_y >= 36 && icon_y <= 60)
			switch(icon_x)
				if(4   to 29)	num = 1
				if(36  to 61)	num = 2
				if(68  to 93)	num = 3
				if(100 to 125)	num = 4
		else if (icon_y >= 4 && icon_y <= 28)
			switch(icon_x)
				if(4   to 29)	num = 5
				if(36  to 61)	num = 6
				if(68  to 93)	num = 7
		if(num)
			var/mob/living/carbon/human/H = usr
			if(H.next_move > world.time)	return
			if(!H.equipped() && src.master.contents.len >= num)
				var/obj/O = src.master.contents[num]
				O.attack_hand(H)
			else if(H.equipped() && src.master.contents.len < num)
				var/obj/item/I = H.equipped()
				src.master.attackby(I, H)
			H.next_move = world.time + 10
	return

/obj/screen/close
	name = ""
	screen_loc = "6:16,6"
	icon = 'icons/mob/screen1items.dmi'
	icon_state = "x"
	layer = 19
	master = null

/obj/screen/close/Click()
	if (src.master && usr && !usr.stat)	src.master:close(usr)
	return

/obj/screen/grab
	name = "grab"
	master = null

/obj/screen/storage
	name = ""
	icon = 'icons/mob/screen1items.dmi'
	screen_loc = "6:16,6"
	layer = 19
	alpha = 220
	master = null

/obj/landmark/start
	name = "start"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x"
	anchored = 1.0

/obj/table
	name = "table"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "table"
	density = 1
	anchored = 1.0
	layer = 2.8

/obj/table/woodentable
	name = "wooden table"
	icon_state = "pctable"
	desc = "This thing receives bashes!"

/obj/table/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	if(ishuman(mover) && (locate(type) in mover.loc))	return 1
	if(mover.flags & 2)	return 1
	else	return 0

/obj/table/CheckExit(atom/movable/O as mob|obj, target as turf)
	if (istype(O, /obj/beam) || O.flags & 2)	return 1
	if (ishuman(O) && (locate(type) in O.loc))	return 1
	if (get_dir(O.loc, target) == src.dir)		return 0
	return 1

/*
/obj/table/HasEntered(mob/AM as mob)
	if(ishuman(AM) && AM.pixel_y == 0)	animate(AM, pixel_y=14, time=7)
	..()

/obj/table/Uncrossed(atom/movable/O)
	if(ishuman(O) && O.pixel_y < 8)	animate(O, pixel_y=0, time=7)
	..()
*/

/obj/table/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if (istype(W,/obj/item/weapon/armblade))	return

	if (isgrab(W))
		var/obj/item/weapon/grab/G = W

		if(G.attempt_face_slam())	return face_slam(G)

		G.affecting.loc = src.loc
		G.affecting.Weaken(5)
		src.visible_message("[SRED][chaticon(G.assailant)] puts [chaticon(G.affecting)] on the table.[_S]")
		del(W)
		return

	user.friendly_approach(src)
	user.drop_from_slot(W)
	playsound(src.loc, 'sound/jbsounds/table_set.ogg', 50, 1)
	if(W && W.loc)
		W.loc = src.loc
		W.layer = 4.1
		if(params)	W.pixOffset(params, user, pixel_x, pixel_y)
	return

/obj/table/attack_hand(mob/user as mob)
	..()
	if (in_range(src, user) && !user.stat && !user.paralysis)
		if(user.a_intent == "hurt")
			var/s = (user.organs["l_hand"] && user.organs["r_hand"] && !user.other_equipped()) ? "s" : ""
			user.visible_message("[SRED]<I>[chaticon(user)] slams [his(user)] fist[s] on <B>[src]</B>!</I>[_S]")
			playsound(src.loc, 'sound/jbsounds/table_slam.ogg', 50, 1)
			user.approach_animation(src)
			for(var/obj/item/I in src.loc)	shake_animation(I)
		else
			user.visible_message("[chaticon(user)] taps [his(user)] fingers on <B>[src]</B>.[_S]")
			playsound(src.loc, 'sound/jbsounds/table_fingertap.ogg', 50, 1)
	return
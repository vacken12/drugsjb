/obj/item/weapon/storage
	icon = 'icons/obj/JB_objs.dmi'
	name = "storage"
	var/list/can_hold = new/list()
	var/can_hold_only = 0
	var/obj/screen/storage/boxes = null
	var/obj/screen/close/closer = null
	w_class = 3.0
	hitsound = list('sound/jbsounds/atk_soft1.ogg','sound/jbsounds/atk_soft2.ogg','sound/jbsounds/atk_soft3.ogg','sound/jbsounds/atk_soft4.ogg')

/obj/item/weapon/storage/briefcase
	name = "briefcase"
	icon_state = "briefcase"
	flags = FPRINT | TABLEPASS
	force = 8.0
	throw_speed = 1
	throw_range = 4
	w_class = 4.0
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')

/obj/item/weapon/storage/firstaid
	name = "First-Aid Kit"
	icon_state = "firstaid"
	desc = "For all your medical needs."
	throw_speed = 2
	throw_range = 8
	can_hold = list("/obj/item/weapon/medical/bruise_pack","/obj/item/weapon/medical/ointment")

/obj/item/weapon/storage/firstaid/New()
	..()
	new /obj/item/weapon/medical/bruise_pack(src)
	new /obj/item/weapon/medical/bruise_pack(src)
	new /obj/item/weapon/medical/bruise_pack(src)
	new /obj/item/weapon/medical/ointment(src)
	new /obj/item/weapon/medical/ointment(src)
	return

/obj/item/weapon/storage/proc/return_inv()
	var/list/L = list(  )
	L += src.contents
	for(var/obj/item/weapon/storage/S in src)	L += S.return_inv()
	return L

/obj/item/weapon/storage/proc/update_inv(mob/user as mob)
	if(!user.client)	return
	if(user.s_active && user.s_active != src)	user.s_active.hide_from(user)
	src.hide_from(user)
	user.client.screen += src.boxes
	user.client.screen += src.closer
	user.client.screen += src.contents
	user.s_active = src
	src.orient_objs(6, 7, 9, 6)

/obj/item/weapon/storage/proc/hide_from(mob/user as mob)
	if(!user.client)	return
	user.client.screen -= src.boxes
	user.client.screen -= src.closer
	user.client.screen -= src.contents
	user.s_active = null
	return

/obj/item/weapon/storage/proc/show_to(mob/user as mob)
	if(!user.client)	return
	update_inv(user)
	playsound(get_turf(src), "rustle", 50, 0, -5)
	return

/obj/item/weapon/storage/proc/close(mob/user as mob)
	src.hide_from(user)
	playsound(get_turf(src), "rustle", 50, 0, -5)
	return

/obj/item/weapon/storage/proc/orient_objs(tx, ty, mx, my)
	var/cx = tx
	var/cy = ty
	for(var/obj/O in src.contents)
		O.screen_loc = "[cx]:16,[cy]"
		O.layer = 20
		cx++
		if (cx > mx)
			cx = tx
			cy--
	return

/obj/item/weapon/storage/proc/get_total_weight()
	var/n = 0
	for(var/obj/item/I in src)	n += I.w_class
	return n

/obj/item/weapon/storage/attackby(obj/item/W as obj, mob/user as mob)
	var/ok = 0

	if(can_hold.len)	for(var/A in can_hold)	if(istype(W, text2path(A) )) ok = 1
	if(W.w_class < 3 && !can_hold_only)	ok = 1

	if(src.contents.len >= 7 || src.loc == W)	ok = 0

	if(!ok)
		user << "[SRED][capitalize(chaticon(src))] cannot hold [chaticon(W)].[_S]"
		return

	if(istype(src, /obj/item/weapon/storage/pocket) && src.get_total_weight()+W.w_class >= 6)
		user << "[SRED]This pocket is full.[_S]"
		return

	user.u_equip(W)
	W.loc = src
	if (user.client && user.s_active != src)	user.client.screen -= W
	W.dropped(user)

	update_inv(user)
	user.visible_message("[chaticon(user)] puts [chaticon(W)] inside [chaticon(src)].[_S]")
	playsound(get_turf(src), 'sound/jbsounds/pickup.ogg', 15, 1)
	return

/obj/item/weapon/storage/dropped(mob/user as mob)
	src.orient_objs(6, 7, 9, 6)
	return

/obj/item/weapon/storage/MouseDrop(over_object, src_location, over_location)
	..()
	if ((over_object == usr && (in_range(src, usr) || usr.contents.Find(src))))
		if (usr.s_active)
			usr.s_active.close(usr)
		src.show_to(usr)
	return

/obj/item/weapon/storage/attack_hand(mob/user as mob)
	if (src.loc == user)
		if (user.s_active)	user.s_active.close(user)
		src.show_to(user)
	else
		..()
		for(var/mob/M in range(1))	if (M.s_active == src)	src.close(M)
		src.orient_objs(6, 7, 9, 6)
	return

/obj/item/weapon/storage/New()
	..()
	src.boxes = new /obj/screen/storage(  )
	src.boxes.master = src
	src.closer = new /obj/screen/close(  )
	src.closer.master = src
	spawn( 5 )
		src.orient_objs(6, 7, 9, 6)
		return
	return
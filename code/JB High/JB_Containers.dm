/obj/container
	density = 1
	anchored = 1.0
	layer = 2.8
	filters = filter(type="drop_shadow", size=1, x=0)
	var/list/can_hold = new/list()
	var/obj/screen/storage/boxes = null
	var/obj/screen/close/closer = null
	var/max_w_class = 3.0
	var/open_sound = "rustle"
	var/close_sound = "rustle"

/obj/container/proc/return_inv()
	var/list/L = list()
	L += src.contents
	return L

/obj/container/proc/update_inv(mob/user as mob)
	if(!user.client)	return
	if(user.s_active && user.s_active != src)	user.s_active.hide_from(user)
	src.hide_from(user)
	user.client.screen += src.boxes
	user.client.screen += src.closer
	user.client.screen += src.contents
	user.s_active = src
	src.orient_objs(6, 7, 9, 6)

/obj/container/proc/hide_from(mob/user as mob)
	if(!user.client)	return
	user.client.screen -= src.boxes
	user.client.screen -= src.closer
	user.client.screen -= src.contents
	user.s_active = null
	return

/obj/container/proc/show_to(mob/user as mob)
	if(!user.client)	return
	update_inv(user)
	playsound(src.loc, open_sound, 50, 0)
	return

/obj/container/proc/close(mob/user as mob)
	src.hide_from(user)
	playsound(src.loc, close_sound, 50, 0)
	return

/obj/container/proc/orient_objs(tx, ty, mx, my)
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

/obj/container/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(istype(W,/obj/item/weapon/armblade))	return

	if(isgrab(W) && !istype(src,/obj/container/toilet))
		var/obj/item/weapon/grab/G = W
		if(G.attempt_face_slam())	return face_slam(G)

	var/ok = 0
	if(W.w_class <= max_w_class) ok = 1
	if(can_hold.len)	for(var/A in can_hold)	if(istype(W, text2path(A) )) ok = 1

	if(!ok || src.contents.len >= 7 || src.loc == W)
		user << "[SRED]\icon[src] The [src.name] cannot hold [W].[_S]"
		return

	user.u_equip(W)
	W.loc = src
	if (user.client && user.s_active != src)	user.client.screen -= W
	W.dropped(user)

	update_inv(user)

	user.visible_message("[chaticon(user)] puts [chaticon(W)] inside [chaticon(src)].[_S]")
	playsound(src.loc, 'sound/jbsounds/pickup.ogg', 15, 1)
	user.approach_animation(src)
	return

/obj/container/MouseDrop(over_object, src_location, over_location)
	..()
	if ((over_object == usr && (in_range(src, usr) || usr.contents.Find(src))))
		if (usr.s_active)	usr.s_active.close(usr)
		src.show_to(usr)
	return

/obj/container/attack_hand(mob/user as mob)
	src.orient_objs(6, 7, 9, 6)
	if (in_range(src, user) || user.contents.Find(src))
		if (user.s_active)	user.s_active.close(user)
		src.show_to(user)
	return

/obj/container/New()
	src.boxes = new /obj/screen/storage(  )
	src.boxes.master = src
	src.closer = new /obj/screen/close(  )
	src.closer.master = src
	spawn( 5 )
		src.orient_objs(6, 7, 9, 6)
		return
	return

/obj/container/getabako
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "getabako"
	desc = "Even if you weren't wearing geta, your shoes go in here."
	name = "getabako"
	max_w_class = 2.0
	can_hold = list("/obj/item/clothing/shoes")

	New()
		..()
		var/colour = pick("black","brown")
		var/new_shoe = text2path("/obj/item/clothing/shoes/[colour]")
		new new_shoe(src)
		new new_shoe(src)

/obj/container/bookshelf
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bookshelf"
	desc = "All of the supposed classics, but none of the best manga."
	name = "bookshelf"
	max_w_class = 2.0
	opacity = 1
	can_hold = list("/obj/item/weapon/book","/obj/item/weapon/textbook")

	New()
		..()
		var/R = rand(4,7)
		for(var/i=1 to R)
			if		(prob(10))	new/obj/item/weapon/book/chemistry(src)
			else if	(prob(10))	new/obj/item/weapon/book/stats(src)
			else if	(prob(10))	new/obj/item/weapon/book/cookbook(src)
			else				new/obj/item/weapon/book/generic(src)

/obj/container/filecabinet
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "filecabinet"
	name = "file cabinet"
	open_sound = 'sound/jbsounds/closet_open.ogg'
	close_sound ='sound/jbsounds/closet_close.ogg'
	max_w_class = 1.0
	can_hold = list("/obj/item/weapon/folder")

	New()
		..()
		var/num = rand(0,5)
		for(var/i=0, i<num, i++)
			if(prob(35))	new/obj/item/weapon/paper(src)
			else			new/obj/item/weapon/folder(src)

/obj/container/searchable_boxes
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "box"
	name = "box"
	desc = "Usually contains surplus school supplies and confiscated nonsense."
	max_w_class = 4.0
	open_sound = 'sound/jbsounds/box_open.ogg'
	close_sound ='sound/jbsounds/box_close.ogg'

	drawers
		name = "drawer"
		icon_state = "kitchenshelf"
		open_sound = 'sound/jbsounds/closet_open.ogg'
		close_sound ='sound/jbsounds/closet_close.ogg'
		can_hold = list("/obj/item/weapon/bandages")
		max_w_class = 3.0
		density = 0

	New()
		..()
		var/list/generic_item_spawns = list("weapon/key_padlock","weapon/pliers","weapon/switchblade/comb","weapon/flashlight",\
		"weapon/pen","weapon/ruler","weapon/nails","weapon/hammer","weapon/twohanded/plank","weapon/sheet/yen","weapon/folder","weapon/folder")

		if(prob(66)) generic_item_spawns += "weapon/handcuffs/tape"

		if(istype(src.loc.loc, /area))
			var/area/A = src.loc.loc
			if(istype(A,/area/school/cellar))
				generic_item_spawns += list("weapon/handcuffs","weapon/switchblade","weapon/twohanded/bentpipe",\
				"weapon/twohanded/bat/metal","weapon/rc/glass/flask/[pick("a","b","c","d","e","f","g","h")]",\
				"weapon/folder","weapon/book/poisons","weapon/book/poisons","clothing/glasses/blindfold")
				if(prob(66)) generic_item_spawns += "weapon/twohanded/axe"
			else if(istype(A,/area/school/kitchen))
				generic_item_spawns.Cut()
				generic_item_spawns += list("weapon/folder")
				generic_item_spawns += list("weapon/rc/ketchup","weapon/storage/rice","weapon/storage/nori","weapon/storage/eggs",\
				"weapon/rc/glass/pot/pan","weapon/rc/ketchup/vegoil","weapon/rc/food/snacks/nasu","weapon/rc/food/snacks/ramen",\
				"weapon/cleaver")
			else if(istype(A,/area/school/gym_eq))
				generic_item_spawns += list("weapon/twohanded/broom","weapon/bikehorn","weapon/rc/food/snacks/banana","weapon/twohanded/bat",\
				"weapon/twohanded/bat","clothing/mask/noh","clothing/mask/noh")
			else if(istype(A,/area/school/nurse))
				generic_item_spawns.Cut()
				generic_item_spawns += list("weapon/bandages","weapon/bandages","weapon/bandages","weapon/rc/pill/stox","weapon/rc/syringe",\
				"weapon/rc/glass/flask/[pick("a","b","c","d","e","f","g","h")]")
			else if(istype(A,/area/school/freezer))
				generic_item_spawns += list("weapon/twohanded/billhook","weapon/rc/ketchup","clothing/suit/apron",\
				"weapon/rc/food/snacks/humanmeat","weapon/rc/glass/pot","weapon/rc/food/snacks/humanmeat/fish",\
				"weapon/folder","weapon/folder",\
				"weapon/rc/glass/flask/[pick("a","b","c","d","e","f","g","h")]")
				src.dir = pick(WEST,EAST)
				src.open_sound = 'sound/jbsounds/chest_open.ogg'
				src.close_sound ='sound/jbsounds/chest_close.ogg'
			else if(istype(A,/area/school/library))
				generic_item_spawns += list("weapon/twohanded/broom","weapon/boxcutter","weapon/folder","clothing/mask/noh")
			else if(istype(A,/area/school/teacher))
				generic_item_spawns += list("weapon/rc/food/drinks/cola/yebichu")
				if(prob(50))	generic_item_spawns += list("weapon/boxcutter")

		var/C
		var/how_many_items_spawn = min(rand(2,6),rand(2,6))
		for(C=0,C<how_many_items_spawn, C++)
			var item_path = text2path("/obj/item/[pick(generic_item_spawns)]")
			if(ispath(item_path))
				var/obj/item/I = new item_path
				I.loc = src
				if(istype(I, /obj/item/weapon/sheet/yen))
					var/obj/item/weapon/sheet/yen/Y = I
					Y.amount = rand(6,154)

		if(src.loc && istype(src.loc.loc, /area/school/nurse) && src.contents.len <= 5 && prob(20))
			if(locate(/obj/item/clothing/suit/nurse) in world)	return
			new/obj/item/clothing/suit/nurse(src)
			new/obj/item/clothing/head/nurse(src)
		else if(src.loc && istype(src.loc.loc, /area/school/janitor) && src.contents.len <= 5 && prob(60))
			if(locate(/obj/item/clothing/suit/maid) in world)	return
			new/obj/item/clothing/suit/maid(src)
			new/obj/item/clothing/head/maid(src)

/*		LOCKERS		*/
/obj/closet
	desc = "For holding books, bags, geeks and metaphorical skeletons."
	name = "closet"
	icon = 'icons/obj/JB_closet.dmi'
	icon_state = "closed"
	density = 1
	anchored = 1.0
	filters = filter(type="drop_shadow", size=1, x=0)
	var/icon_closed = "closed"
	var/icon_opened = "open"
	var/opened = 0
	flags = FPRINT

/obj/closet/gym
	name = "Gym Uniforms"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "lockerwallclosed"
	icon_closed = "lockerwallclosed"
	icon_opened = "lockerwallopen"
	desc = "The Janitor would have a field day with this."
	density = 1.0
	anchored = 1.0

	New()
		..()
		switch(name)
			if("Male Swimsuits")	for(var/i = 1 to 4) new/obj/item/clothing/bottom/swimbriefs(src)
			if("Female Swimsuits")	for(var/i = 1 to 4) new/obj/item/clothing/under/swimsuit(src)
			if("Towels")			for(var/i = 1 to 4) new/obj/item/clothing/head/towel(src)
			else
				for(var/i = 1 to 3)
					new/obj/item/clothing/under/gymshirt(src)
					new/obj/item/clothing/bottom/gymshorts(src)

/obj/closet/trash
	name = "trash can"
	desc = "The perfect hiding spot for weaklings."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state  = "trashcanclosed"
	icon_closed = "trashcanclosed"
	icon_opened = "trashcanopen"
	anchored = 0.0
	New()
		..()
		overlays += new/image(icon, src.loc, "trashcan", 4.098, NORTH)

/obj/closet/fridge
	name = "refrigerator"
	desc = "No ice cream, but at least there's not a head inside."
	icon = 'icons/obj/JB_closet.dmi'
	icon_state  = "fridge_closed"
	icon_closed = "fridge_closed"
	icon_opened = "fridge_open"
	sound_close = 'sound/jbsounds/fridge_close.ogg'
	sound_open = 'sound/jbsounds/fridge_open.ogg'
	New()
		..()
		var/A = rand(6,8)
		for(var/i=1 to A)	new/obj/item/weapon/rc/food/snacks/humanmeat/fish(src)

/obj/container/classdesk
	name = "desk"
	desc = "Perfect for applying faces to."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "table"
	open_sound = 'sound/jbsounds/desk_open.ogg'
	close_sound ='sound/jbsounds/desk_close.ogg'
	dir = EAST
	max_w_class = 1.0
	layer = 4.1
	anchored = 0
	can_hold = list("/obj/item/weapon/ruler","/obj/item/weapon/eraser","/obj/item/weapon/textbook","/obj/item/weapon/storage/duffelbag",\
"/obj/item/weapon/ruler","/obj/item/weapon/scissors","/obj/item/weapon/tongs","/obj/item/weapon/wrench","/obj/item/weapon/fissioncase")

/obj/container/classdesk/New()
	..()
	if(prob(10))	new /obj/item/weapon/rc/food/snacks/chalk(src)
	if(prob(10))	new /obj/item/weapon/pen/pencil(src)
	if(prob(10))	new /obj/item/weapon/pen(src)
	if(prob(10))	new /obj/item/weapon/scissors(src)
	if(prob(10))	new /obj/item/weapon/ruler(src)
	if(prob(10))	new /obj/item/weapon/eraser(src)
	if(prob(20))	new /obj/item/clothing/mask/gum(src)

/obj/container/classdesk/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover, /obj/beam) || mover.flags & 2)	return 1
	if(air_group || (height==0))					return 1
	if(istype(mover, type))							return 0
	if(get_dir(loc, target) == dir)					return 0
	else return 1

/obj/container/classdesk/CheckExit(atom/movable/O as mob|obj, target as turf)
	if(istype(O, /obj/beam) || O.flags & 2)			return 1
	if(get_dir(O.loc, target) == src.dir)			return 0
	return 1

/obj/container/classdesk/Move()
	..()
	src.layer = (src.dir == NORTH ? OBJ_LAYER : 4.1)

/obj/container/classdesk/proc/rot(n as num)
	if(isnum(n))	src.dir = n
	src.layer = (src.dir == NORTH ? OBJ_LAYER : 4.1)

	for(var/obj/stool/chair/classroom/CD in src.loc)	if(CD.dir != dir)	CD.rot(dir)

	for(var/mob/living/carbon/human/H in src.loc)	H.change_dir(dir)
	return

/obj/container/classdesk/verb/Rotate_CW()
	set name = "Rotate (CW)"
	set src in oview(1)

	if(ishuman(usr) && !usr.stat && !usr.lying && !usr.stunned && usr.client && in_range(src, usr))	return rot(turn(src.dir, -90))

/obj/container/classdesk/verb/Rotate_CCW()
	set name = "Rotate (CCW)"
	set src in oview(1)

	if(ishuman(usr) && !usr.stat && !usr.lying && !usr.stunned && usr.client && in_range(src, usr))	return rot(turn(src.dir, 90))


/obj/container/classdesk/MouseDrop(over_object,src_location,over_location,src_control,over_control,params)
	..()
	if(params && ("shift" in params2list(params)) && ishuman(over_object) && in_range(over_object, src))
		var/mob/living/carbon/human/H = over_object
		if(H.stat || H.lying || !H.client)	return

		H << browse_rsc('icons/COOL2.gif', "gif2.gif")
		var/dat = "<HTML><HEAD><meta charset=\"utf-8\" /><STYLE>a{font-size: 16px;font-weight: 500;color:red;}\
body{font-size:18px;color:#00BFFF;font-family:'Courier New',monospace;background:url(\'gif2.gif\');background-color:#FFB6C1;}\
</STYLE></HEAD><BODY><CENTER><DIV><B>[src.name]</B></DIV><BR><a href='?src=\ref[src];h=desk'>FUCK!</a></CENTER></BODY></HTML>"
		H << browse(dat, "window=H[src.name];size=200x250")
		onclose(H, "H[src.name]")
		return

/obj/container/classdesk/Topic(href, href_list)
	if (href_list["h"] && ishuman(usr) && usr.last_special <= world.time)
		var/mob/living/carbon/human/H = usr

		if(H.stat || !in_range(src, H))
			H << browse(null, "window=H[src.name]")
			return

		if(H.is_covered("groin"))
			H << "[SMAG]My parts are covered![_S]"
			return

		var/vrb = H.gender == FEMALE	? pick("rubs her pussy against the edge of", "grinds against", "fucks") \
									 	: pick("fucks","penetrates","makes sweet love to","shoves his dick into")
		playsound(H.loc, "fuck", 75)
		H.friendly_approach(src)
		H.visible_message("[SSEX][chaticon(H)] [vrb] [chaticon(src)]![_S]")
		H.last_special = world.time + 6
		H.h_scene_meter+=(prob(85)?1:0)
		H.denpa_up(0.005,0.3)
		if(H.h_scene_meter >= 50)	H.h_scene_finish()
		if(H.pain && prob(H.h_scene_meter*1.5))	flick("love",H.pain)
		if(H.gender == FEMALE && prob(10))		H.emote("moan")
	return
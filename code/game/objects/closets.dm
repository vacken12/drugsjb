/obj/closet
	var/sound_close = 'sound/jbsounds/locker_close.ogg'
	var/sound_open = 'sound/jbsounds/locker_open.ogg'
	var/last_shake = 0

/obj/closet/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	return opened

/obj/closet/proc/can_open()
	return 1

/obj/closet/proc/can_close()
	for(var/obj/closet/closet in get_turf(src))	if(closet != src)	return 0
	return 1

/obj/closet/proc/dump_contents()
	for (var/obj/item/I in src)		I.loc = src.loc
	for (var/obj/overlay/o in src)	o.loc = src.loc

	for(var/mob/M in src)
		M.loc = src.loc
		if (M.client)
			M.client.eye = M.client.mob
			M.client.perspective = MOB_PERSPECTIVE

/obj/closet/proc/open()
	if (src.opened)			return 0
	if (!src.can_open())	return 0

	src.dump_contents()

	if(istype(src,/obj/closet/fridge))	src.set_light(2, 1, LIGHT_COLOR_YELLOW)
	src.icon_state = src.icon_opened
	src.opened = 1
	playsound(src.loc, sound_open, 60, 0, -3)
	return 1

/obj/closet/proc/close()
	if (!src.opened)		return 0
	if (!src.can_close())	return 0

	for (var/obj/item/I in src.loc)		if (!I.anchored)	I.loc = src
	for (var/obj/overlay/o in src.loc)	if (!o.anchored)	o.loc = src

	for (var/mob/M in src.loc)
		if (M.buckled || isghost(M) || isnoise(M))	continue

		if (M.client)
			M.client.perspective = EYE_PERSPECTIVE
			M.client.eye = src

		M.loc = src

	if(istype(src,/obj/closet/fridge))	src.set_light(0)
	src.icon_state = src.icon_closed
	src.opened = 0
	playsound(src.loc, sound_close, 60, 0, -3)
	return 1

/obj/closet/proc/toggle()
	if (src.opened)	return src.close()
	return src.open()

/obj/closet/attackby(obj/item/weapon/W as obj, mob/user as mob, params)
	if (istype(W,/obj/item/weapon/armblade))	return
	if (src.opened)
		if (isgrab(W))	src.MouseDrop_T(W:affecting, user)
		usr.drop_from_slot(W)
		if (W)
			W.loc = src.loc
			if(params)	W.pixOffset(params, user, pixel_x, pixel_y)

		if(istype(W, /obj/item/weapon/sheet/yen) && ishuman(user) && user.mind && \
		( user.mind.special_role in list("B.G.S. Agent","D.O.S. Agent", "C.P.S. Agent") ) )
			var/mob/living/carbon/human/H   = user
			var/obj/item/weapon/sheet/yen/Y = W
			if(Y.amount >= 50)
				var/amt_of_points = floor(Y.amount / 50)
				Y.amount -= amt_of_points * 50
				H.culprit_points += amt_of_points
				H << "<BR><B>[SRED]You turn [chaticon(Y)] into [amt_of_points] ZC.[_S] You now have [H.culprit_points].</B>"
				if(Y.amount <= 0)	del(Y)
				src.show_arsenal(H)
	else
		if(isgrab(W))
			var/obj/item/weapon/grab/G = W
			if(G.attempt_face_slam())	return face_slam(G)
		src.attack_hand(user)
	return

/obj/closet/MouseDrop_T(atom/movable/O as mob|obj, mob/user as mob)
	if (!istype(O, /atom/movable) || get_dist(user, src) > 1 || get_dist(user, O) > 1 || O.anchored || user.loc==null || !src.opened\
|| istype(O, /obj/closet) || !istype(user.loc, /turf) || !istype(O.loc, /turf) || user.stat || user.stunned || user.lying || isnoise(user))
		return
	O.loc = src.loc
	if(user.pulling == O)	user.pulling = null
	user.visible_message("[SRED][chaticon(user)] stuffs [chaticon(O)] into [chaticon(src)]![_S]")
	if(src.opened)	src.close()
	return

/obj/closet/relaymove(mob/user as mob)
	if (user.stat)	return

	if (src.icon == 'icons/obj/JB_closet.dmi' && src.dir == SOUTH)
		var/mob/living/carbon/human/H = locate(/mob/living/carbon/human) in get_step(src, src.dir)
		if(H && H.client && !H.lying && !H.stat)
			if(src.last_shake < world.time)
				playsound(src.loc, 'sound/jbsounds/closet_thud.ogg', 50)
				shake_animation(src)
				src.last_shake = world.time + 10
			return 0

	if (!src.open())
		user << "[SBLU]It won't budge![_S]"
		for (var/mob/M in hearers(src, null))	M << "<FONT size=[max(0, 5 - get_dist(src, M))]>BANG, bang!</FONT>"

/obj/closet/attack_hand(mob/user as mob)
	if (!src.toggle())
		usr << "[SBLU]It won't budge![_S]"

	if(src.opened && user.mind && (user.mind.special_role in list ("B.G.S. Agent","C.P.S. Agent","D.O.S. Agent")))
		src.show_arsenal(user)
		user << 'sound/jbsounds/arsenal1.ogg'
		user.machine = src

/obj/closet/proc/show_arsenal(mob/user as mob)
	user << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 24px;font-weight:bold;color:red;}a{color:maroon;}a:hover{color:red;}\
	i{font-size:10px;}hr{border: 1px dashed silver;}\
	body{font-size:14px;background-color:black;color:silver;font-family:'Courier New',monospace;background:url(\'gif.gif\')}\
	</STYLE></HEAD><BODY><CENTER>"
	var/bleh = ""

	if(user.mind)
		switch(user.mind.special_role)
			if("C.P.S. Agent")
				bleh = "\
<HR><DIV>C.P.S. GEAR</DIV><HR>\
<A href='byond://?src=\ref[src];item=itbegun'>I.T.B.E. M1911</A> (10)<BR>\
<A href='byond://?src=\ref[src];item=itbemag'>M1911 MAG</A> (4)<BR>\
<A href='byond://?src=\ref[src];item=blndfld'>BLINDFOLD OF TRUE SIGHT</A> (7)<BR>\
<A href='byond://?src=\ref[src];item=ctrlclr'>CONTROL REMOTE</A> (8)<BR>\
<A href='byond://?src=\ref[src];item=votarye'>VOTARY EMBRYO</A> (3)<BR>\
<A href='byond://?src=\ref[src];item=btypesh'>STUDENT PHYS. HEALTH SHEET</A> (4)<BR>\
"

			if("B.G.S. Agent")
				bleh = "\
<HR><DIV>B.G.S. GEAR</DIV><HR>\
<A href='byond://?src=\ref[src];item=p220gun'>SIG SAUER P220</A> (10)<BR>\
<A href='byond://?src=\ref[src];item=p220mag'>P220 MAG</A> (4)<BR>\
<A href='byond://?src=\ref[src];item=bugskit'>LISTENING KIT</A> (10)<BR>\
<A href='byond://?src=\ref[src];item=instafa'>INST. 1ST AID KIT</A> (10)<BR>\
<A href='byond://?src=\ref[src];item=sdaicon'>PROTOTYPE BEAM KATANA</A> (14)<BR>\
"

			if("D.O.S. Agent")
				bleh = "\
<HR><DIV>D.O.S. GEAR</DIV><HR>\
<A href='byond://?src=\ref[src];item=nm57gun'>NEW NAMBU M57</A> (10)<BR>\
<A href='byond://?src=\ref[src];item=nm57mag'>M57 MAG</A> (4)<BR>\
<A href='byond://?src=\ref[src];item=teksuit'>TEKSUIT</A> (24)<BR>\
<A href='byond://?src=\ref[src];item=higonok'>HIGONOKAMI</A> (5)<BR>\
<A href='byond://?src=\ref[src];item=gasnade'>AGENT ORANGE GRENADE</A> (6)<BR>\
<A href='byond://?src=\ref[src];item=gasmask'>GAS MASK</A> (2)<BR>\
<A href='byond://?src=\ref[src];item=smoking'>CIGAR</A> (2)<BR>\
<A href='byond://?src=\ref[src];item=chstrig'>CHEST RIG</A> (4)<BR>\
"

	var/X = 0.0
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		X = H.culprit_points

	dat += "<HR><DIV>ARSENAL</DIV><B>[X] ZC</B><BR><I>1 ZC = 50 <S>Y</S></I><HR>\
<A href='byond://?src=\ref[src];item=killpen'>KNOCK-OUT PEN</A> (12)<BR>\
<A href='byond://?src=\ref[src];item=cyanide'>CYANIDE TABLET</A> (12)<BR>\
<A href='byond://?src=\ref[src];item=flabang'>FLASHBANG</A> (5)<BR>\
<A href='byond://?src=\ref[src];item=silncer'>SILENCER</A> (2)<BR>\
<A href='byond://?src=\ref[src];item=bcharge'>BREACHING CHARGE</A> (9)<BR>\
<A href='byond://?src=\ref[src];item=jerrcan'>JERRYCAN</A> (8)<BR>\
<A href='byond://?src=\ref[src];item=skebomb'>SAKE</A> (6)<BR>\
<A href='byond://?src=\ref[src];item=zippolg'>ZIPPO LIGHTER</A> (2)<BR>\
<A href='byond://?src=\ref[src];item=skimask'>BALACLAVA</A> (3)<BR>\
<A href='byond://?src=\ref[src];item=nvgoggl'>NIGHT VISION GOGGLES</A> (3)<BR>\
<A href='byond://?src=\ref[src];item=bertrap'>BEARTRAP</A> (6)<BR>\
<A href='byond://?src=\ref[src];item=crowbar'>CROWBAR</A> (4)<BR>\
[bleh]\
<HR></CENTER></BODY></HTML>"
	user << browse(dat, "window=arsenal;size=300x500")
	onclose(user, "arsenal")


/obj/closet/Topic(href, href_list)
	..()
	if (!src || usr.stat || usr.restrained() || get_dist(src,usr) > 1 || !ishuman(usr))	return
	var/mob/living/carbon/human/H = usr
	if (in_range(src, usr) && istype(src.loc, /turf))
		switch(href_list["item"])
//Normal Gear
			if("killpen")	buy(H, /obj/item/weapon/pen/sleepypen,			12)
			if("cyanide")	buy(H, /obj/item/weapon/rc/pill/cyanide,		12)
			if("flabang")	buy(H, /obj/item/weapon/flashbang,				5)
			if("silncer")	buy(H, /obj/item/weapon/silencer,				2)
			if("bcharge")	buy(H, /obj/item/weapon/bcharge,				9)
			if("jerrcan")	buy(H, /obj/item/weapon/rc/ketchup/jerrycan,	8)
			if("skebomb")	buy(H, /obj/item/weapon/molotov,				6)
			if("zippolg")	buy(H, /obj/item/weapon/zippo,					2)
			if("skimask")	buy(H, /obj/item/clothing/mask/noh/ski,			3)
			if("nvgoggl")	buy(H, /obj/item/clothing/glasses/nvg,			3)
			if("bertrap")	buy(H, /obj/item/weapon/beartrap,				6)
			if("crowbar")	buy(H, /obj/item/weapon/twohanded/crowbar,		4)

//C.P.S. Gear
			if("itbegun")	buy(H, /obj/item/weapon/gun/itbegun,			10)
			if("itbemag")	buy(H, /obj/item/weapon/magazine,				4)
			if("blndfld")	buy(H, /obj/item/clothing/glasses/truesight,	7)
			if("ctrlclr")	buy(H, /obj/item/weapon/collar_remote,			8)
			if("votarye")	buy(H, /obj/item/weapon/rc/food/snacks/embryo,	3)
			if("btypesh")	buy(H, /obj/item/weapon/healthsheet,			4)

//B.G.S. Gear
			if("p220gun")	buy(H, /obj/item/weapon/gun/itbegun/sig,		10)
			if("p220mag")	buy(H, /obj/item/weapon/magazine/sig,			4)
			if("bugskit")	buy(H, /obj/item/weapon/storage/listeningkit,	10)
			if("instafa")	buy(H, /obj/item/weapon/rc/fak,					10)
			if("sdaicon")	buy(H, /obj/item/weapon/twohanded/beamkatana,	14)

//D.O.S. Gear
			if("nm57gun")	buy(H, /obj/item/weapon/gun/itbegun/nambu,		10)
			if("nm57mag")	buy(H, /obj/item/weapon/magazine/nambu,			4)
			if("teksuit")	buy(H, /obj/item/clothing/suit/teksuit,			24)
			if("higonok")	buy(H, /obj/item/weapon/higonokami,				5)
			if("gasnade")	buy(H, /obj/item/weapon/gasgrenade,				6)
			if("gasmask")	buy(H, /obj/item/clothing/mask/noh/gas,			2)
			if("smoking")	buy(H, /obj/item/clothing/mask/cigarette/cigar,	2)
			if("chstrig")	buy(H, /obj/item/weapon/storage/chestrig,		4)
	return


/obj/closet/proc/buy(mob/living/carbon/human/user as mob, path, cost)
	if(!ishuman(user) || !ispath(path) || !isnum(cost))	return

	if(user.culprit_points >= cost)
		new path(src.loc)
		user.culprit_points -= cost
		user << 'sound/jbsounds/arsenal3.ogg'
	else
		user << "[SRED]Not enough ZC.[_S]"
		user << 'sound/jbsounds/arsenal2.ogg'

	src.show_arsenal(user)
/obj/cctv
	name = "surveillance monitor"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "cctv"
	desc = "These angles seem impossible. What could be overseeing the school?"
	anchored = 1
	var/showing_z

	light_power = 3
	light_range = 4
	light_color = LIGHT_COLOR_BLUE

/obj/cctv/attack_hand(var/mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit,/obj/item/clothing/suit/teksuit))
			var/list/DL = list()
			for(var/mob/living/carbon/human/H2 in world)	if(H2 != H)	DL |= H2
			DL += "Cancel"
			playsound(src.loc, 'sound/jbsounds/cctv.ogg', 60, 1)
			var/mob/m = input(user, "Which camera should you change to?") as anything in DL
			if(ismob(m) && H.client)
				if(H.pain)				flick("static2", H.pain)
				spawn(7)	if(H && H.pain)	flick("blackfadeout", H.pain)
				H << 'sound/jbsounds/static.ogg'
				H.client.eye = m
				user.machine = src
			return

	var/list/D = list()
	D["1st Floor"] = "1st Floor"
	D["2nd Floor"] = "2nd Floor"
	D["Rooftop"] = "Rooftop"
	D += "Cancel"

	playsound(src.loc, 'sound/jbsounds/cctv.ogg', 60, 1)
	var/t = input(user, "Which camera should you change to?") as anything in D
	user.machine = src
	switch(t)
		if ("1st Floor")	showing_z = 2
		if ("2nd Floor")	showing_z = 3
		if ("Rooftop")		showing_z = 4
		if ("Cancel")
			user.clearmap()
			return 0

	if(showing_z && user.machine == src)	src.drawmap(user)

	if ((get_dist(user, src) > 1 || user.machine != src || user.blinded || !( user.canmove )))	return 0

//////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////
/obj/cctv/proc/drawmap(var/mob/user as mob)
	if(user && user.client && user.client.eye != user)	return

	var/icx = round(world.maxx/16) + 1
	var/icy = round(world.maxy/16) + 1
	var/xoff = round( (icx*16-world.maxx)-2)
	var/yoff = round( (icy*16-world.maxy)-2)
	var/icount = icx * icy
	var/list/imap = list()

	for(var/i = 0; i<icount; i++)
		imap += icon('icons/misc/imap.dmi', "blank")

	for(var/wx = 1 ; wx <= world.maxx; wx++)

		for(var/wy = 1; wy <= world.maxy; wy++)

			var/turf/T = locate(wx, wy, showing_z) //maplevel

			var/colour

			if(!T)
				colour = rgb(0,0,0)

			else
				var/sense = 1
				switch("[T.type]")

					if("/turf/unsimulated/floor")
						colour  = rgb(240,240,240)

					if("/turf/unsimulated/wall", "/turf/unsimulated/wall/other")
						colour  = rgb(140,140,140)
						if(isarea(T.loc) && T.loc.name == "?")	colour = rgb(0,40,0)

					else
						colour = rgb(0,40,0)

				switch(T.icon_state)
					if("AH_F1")		colour = "#A0AD97"
					if("AH_F7")		colour = "#A0AD97"
					if("AH_F5")		colour = "#6F4D26"
					if("AH_F6")		colour = "#C39D47"
					if("AH_F8")		colour = "#A1A1B4"
					if("AH_F9")		colour = "#281619"
					if("AH_F11")	colour = "#B58800"
					if("AH_F12")	colour = "#FFCC99"
					if("AH_F13")	colour = "#42200A"
					if("AH_F14")	colour = "#6B281A"
					if("AH_F15")	colour = "#85511E"
					if("pool")		colour = T.color ? "#34596F" : "#538DAA"
					if("rooftop")	colour = "#F0F0F0"
					if("basement","basement1","basement2","basement2.1")	colour = "#2A2421"
					if("freezerfloor")			colour = "#676767"


				if(sense)
					for(var/atom/AM in T.contents)
						if(istype(AM, /obj/wall_transparent))	colour = rgb(192,192,192)
						if(istype(AM, /obj/machinery/door) || istype(AM, /obj/window)) colour = AM.density ? rgb(0,96,192) : rgb(96,192,128)
						if(istype(AM, /obj/closet) && (locate(/mob) in AM))	colour = rgb(255,0,0)
						if(ishuman(AM))	colour = AM:client ? rgb(255,0,0) : rgb(255,128,128)


			var/ix = round((wx*2+xoff)/32)
			var/iy = round((wy*2+yoff)/32)
			var/rx = ((wx*2+xoff)%32) + 1
			var/ry = ((wy*2+yoff)%32) + 1
			var/icon/I = imap[1+(ix + icx*iy)]
			I.DrawBox(colour, rx, ry, rx+1, ry+1)


	if(user && ismob(user))
		user.clearmap()
		user.mapobjs = list()

		for(var/i=0; i<icount;i++)
			var/obj/screen/H = new /obj/screen()
			H.screen_loc = "[5 + i%icx],[6+ round(i/icx)]"
			H.name = (i==0)?"maprefresh":"map"
			H.master = user

			var/icon/I = imap[i+1]

			H.icon = I
			del(I)
			H.layer = 25
			user.mapobjs += H

		if(user.client)	user.client.screen += user.mapobjs
		src.close(user)

	return


/obj/cctv/proc/close(mob/user)
	var/A = ( user.mind && (user.mind.special_role in list("Mastermind","Grey Noise")) ) ? 5 : 1
	spawn(20*A)
		var/using = null
		if(user.mapobjs)
			for(var/obj/cctv/seccomp in oview(1,user))
				if(seccomp == src)
					user.machine = src
					using = 1
					break
			if(using)
				close(user)
			else
				user.clearmap()


		return

proc/getr(col)
	return hex2num( copytext(col, 2,4))

proc/getg(col)
	return hex2num( copytext(col, 4,6))

proc/getb(col)
	return hex2num( copytext(col, 6))


/mob/proc/clearmap()
	if(src.client)	src.client.screen -= src.mapobjs
	for(var/obj/screen/O in mapobjs)	del(O)

	mapobjs = null
	src.machine = null
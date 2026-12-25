/obj/noticeboard
	name = "Notice Board"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "nboard00"
	flags = FPRINT
	desc = "A board for pinning important notices upon."
	density = 0
	anchored = 1
	var/notices = 0

/obj/noticeboard/attackby(var/obj/item/weapon/O as obj, var/mob/user as mob)
	if (istype(O, /obj/item/weapon/paper))
		if(src.notices >= 3)	user << "[SMAG]<I>There are too many notes!</I>[_S]"
		else
			user.drop_item()
			O.loc = src
			src.notices++
			src.icon_state = "nboard0[notices]"
			user.friendly_approach(src)
			user.visible_message("[SGRN][chaticon(user)] pins [O] to the noticeboard.[_S]",\
			"[SGRN]You pin [O] to the noticeboard.[_S]")
		show(user)
	else if (isgrab(O))
		var/obj/item/weapon/grab/G = O
		if(G.attempt_face_slam())	return face_slam(G)
	else ..()

/obj/noticeboard/examine()
	if(ishuman(usr) && !usr.blinded)	show(usr)
	return

/obj/noticeboard/attack_hand(user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.blinded || H.lying || H.stat)	return
	show(user)
	return 1

/obj/noticeboard/proc/show(user as mob)
	var/dat = "<CENTER><B>Noticeboard</B><BR>"
	for(var/obj/item/weapon/paper/P in src)
		dat += "<A href='?src=\ref[src];read=\ref[P]'>[P.name]</A>"
		if (get_dist(src,usr) <= 1)
			dat += " / <A href='?src=\ref[src];write=\ref[P]'>Write</A>"
			dat += " / <A href='?src=\ref[src];remove=\ref[P]'>Remove</A>"
		dat += "<BR>"
	user << browse("<HEAD><META CHARSET='utf-8'><TITLE>Noticeboard</TITLE></HEAD><BODY TEXT='#D5D6D5' BGCOLOR='#244A34'>[dat]</CENTER></BODY>\
	</HTML>","window=noticeboard;size=400x180")
	onclose(user, "noticeboard")

/obj/noticeboard/Topic(href, href_list)
	..()
	if(usr.stat || usr.blinded || usr.restrained() || !(src in view(usr)))
		usr << browse(null, "window=noticeboard")
		return
	show(usr)
	if (href_list["read"])
		var/obj/item/weapon/paper/P = locate(href_list["read"])
		if ((P && P.loc == src))	P.examine()

	if (get_dist(src,usr) > 1)	return

	if (href_list["remove"])
		if ((usr.stat || usr.restrained()))
			usr << "[SRED]It's a bit hard to remove the notice when you're restrained like this.[_S]"
			return
		var/obj/item/P = locate(href_list["remove"])
		if ((P && P.loc == src))
			P.loc = src.loc
			playsound(usr.loc, 'sound/jbsounds/paper_flip.ogg', 35)
			usr.visible_message("[SRED][chaticon(usr)] rips out [P] from the noticeboard.[_S]",\
			"[SBLU]You remove [P] from the noticeboard.[_S]")
			src.notices--
			src.icon_state = "nboard0[notices]"

	if(href_list["write"])
		if ((usr.stat || usr.restrained()))
			usr << "[SRED]It's a bit hard to write when you're restrained like this.[_S]"
			return
		var/obj/item/P = locate(href_list["write"])

		if((P && P.loc == src))
			if (istype(usr.r_hand, /obj/item/weapon/pen))
				P.attackby(usr.r_hand, usr)
			else
				if (istype(usr.l_hand, /obj/item/weapon/pen))
					P.attackby(usr.l_hand, usr)
				else
					usr << "[SRED]You'll need something to write with![_S]"
	show(usr)
	return
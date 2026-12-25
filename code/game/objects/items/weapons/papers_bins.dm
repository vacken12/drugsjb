/obj/item/weapon/paper
	name = "Paper"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "paper"
	item_state = "paper"
	var/info = null
	layer = 4
	slot_flags = SLOT_HEAD
	dropsound = list('sound/jbsounds/paper_flip.ogg')
	hitsound = list('sound/jbsounds/atk_paper1.ogg')

	throwforce = 0
	w_class = 1.0
	throw_range = 1

/obj/item/weapon/paper/New()

	..()
	set_pix_x_y( rand(-9, 9), rand(-8, 8) )
	return


/obj/item/weapon/paper/examine()
	if(..())
		usr << browse_rsc('icons/COOL3.png', "gif.gif")
		usr << browse("<HTML><HEAD><STYLE>body{line-height:16px;margin-top:15px;background:url(\'gif.gif\')}</STYLE><TITLE>[name]</TITLE>\
		<META CHARSET='utf-8'></HEAD><BODY><TT>[info]</TT></BODY></HTML>", "window=[name]")
		onclose(usr, "[src.name]")
		return 1


/obj/item/weapon/paper/attack_self(mob/user as mob)
	var/n_name = input(user, "What would you like to label the paper?", "Paper Labelling", null)  as text
	n_name = copytext(n_name, 1, 32)
	if ((src.loc == user && user.stat == 0))
		src.name = "paper[n_name ? "- '[n_name]'" : null]"
	return

/obj/item/weapon/paper/attackby(obj/item/weapon/P as obj, mob/user as mob)
	if (src.anchored)	return
	if (istype(P, /obj/item/weapon/pen))
		if(P.icon_state == "pencil_erase")
			if(!src.info)	user << "[SRED]There is nothing to erase.[_S]"
			else
				user << "[SBLU]You erase the writing off of [src].[_S]"
				playsound(user.loc, 'sound/jbsounds/paper_write.ogg', 60, 0)
				src.info = null
				src.icon_state = initial(src.icon_state)
			return
		var/t = strip_html_simple(input(user, "What do you wish to write?", "[name]", null) as null|message)
		if (!t) return
		if ((!in_range(src, usr) && src.loc != user && !( istype(src.loc, /obj/item/weapon/textbook) ) && \
		src.loc.loc != user && user.equipped() != P))
			return
		t = copytext(t,1,MAX_MESSAGE_LEN)
		t = dd_replacetext(t, "\n", "<BR>")
		t = dd_replacetext(t, "\[b\]", "<B>")
		t = dd_replacetext(t, "\[/b\]", "</B>")
		t = dd_replacetext(t, "\[i\]", "<I>")
		t = dd_replacetext(t, "\[/i\]", "</I>")
		t = dd_replacetext(t, "\[u\]", "<U>")
		t = dd_replacetext(t, "\[/u\]", "</U>")
		t = dd_replacetext(t, "\[sign\]", "<font face=vivaldi>[user.real_name]</font>")
		t = "<font face=calligrapher color=[P:ink_color]>[t]</font>"
		src.info += t
		src.icon_state = "paper1"
		user.visible_message("[chaticon(user)] writes on [src].")
		playsound(user.loc, 'sound/jbsounds/paper_write.ogg', 60, 0)
		log_game("[usr.ckey] wrote \"[t]\" on [src] (X.Y.Z: [src.x].[src.y].[src.z])")
	else if (istype(P, /obj/item/weapon/zippo) || istype(P, /obj/item/clothing/mask/cigarette))
		if(isturf(src.loc) && P:lit)
			var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(src.loc)
			G.name = "fire"
			G.flames = 0.0
			G.spread_chance = 3.0
			G.life = rand(15,35)
			G.burn()
			G.visible_message("[SRED]\icon[G] [src] is set on fire![_S]")
			del(src)
	else if (istype(P, /obj/item/weapon/scissors))
		if(src.loc == user)	user.drop_from_slot(src)
		user.visible_message("[chaticon(user)] cuts [chaticon(src)] apart with [chaticon(P)].")
		playsound(user.loc, 'sound/jbsounds/scissors_cut.ogg', 60, 0)
		del(src)
	return

/obj/item/weapon/paper/attack_hand(mob/user as mob)
	if(anchored && isturf(loc))
		user << "[SMAG][chaticon(src)] won't move off the floor.[_S]"
		return
	..()
	return


/obj/item/weapon/paper/proc/noise_write(mob/user as mob)
	if(!isnoise(user))	return

	var/t = strip_html_simple(input(usr, "What do you wish to write?", "[name]", null) as null|message)
	if (!t) return
	t = copytext(t,1,MAX_MESSAGE_LEN)
	t = dd_replacetext(t, "\n", "<BR>")
	t = dd_replacetext(t, "\[b\]", "<B>")
	t = dd_replacetext(t, "\[/b\]", "</B>")
	t = dd_replacetext(t, "\[i\]", "<I>")
	t = dd_replacetext(t, "\[/i\]", "</I>")
	t = dd_replacetext(t, "\[u\]", "<U>")
	t = dd_replacetext(t, "\[/u\]", "</U>")
	t = "<font face=calligrapher color=#000000>[t]</font>"
	info += t
	icon_state = "paper_stamped"
	playsound(loc, 'sound/jbsounds/paper_write.ogg', 60, 0)
	log_game("[user.ckey] wrote \"[t]\" on [src] (X.Y.Z: [x].[y].[z])")


/obj/item/weapon/paper_bin
	name = "paper dispenser"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "paper_bin1"
	desc = "At least you aren't choosing between red or blue paper."
	item_state = "sheet-metal"
	anchored = 1.0

	New()
		..()
		for(var/i = 1 to 10) new/obj/item/weapon/paper(src)

/obj/item/weapon/paper_bin/attack_hand(mob/user as mob, unused, flag)
	if (flag)	return ..()

	if (!locate(/obj/item/weapon/paper) in src)
		user << "[SMAG]Seems I'll just have to use my clothes.[_S]"
		return

	for(var/obj/item/weapon/paper/P in src)
		P.attack_hand(user)
		break
	src.icon_state = "paper_bin[(locate(/obj/item/weapon/paper) in src) ? "1" : ""]"
	playsound(src.loc, 'sound/jbsounds/paper_bin.ogg', 50)
	return
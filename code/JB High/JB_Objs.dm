/*CELLAR LIGHTS*/
/obj/breaker
	name = "circuit breaker"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "breaker"
	var/password = ""

/obj/breaker/attack_hand(mob/user as mob)
	if(icon_state == "breaker0" && !isnoise(user))
		user << "[SRED]The padlock holds the door tightly.[_S]"
		return

	user.machine = src
	var/counter = 0
	var/list/LWs = list()
	for(var/obj/light_switch/LS in world)	LWs += LS

	var/dat = "<HTML><HEAD><STYLE>a {color:white;text-decoration:none;}table td {color:white;text-align:center;font-size: 12px;}\
	td a {display:block;width:90px;height: 45px}\
	body{font-size:16px;background-color:black;color:red;font-family:'Courier New',monospace;}</STYLE></HEAD><BODY><CENTER>\
	<FONT SIZE=\"6\">CIRCUIT BREAKER</FONT><TABLE>"
	var/dat2 = ""
	for(var/obj/light_switch/LS in world)
		var/area/A = get_area(LS)
		if(A.name == "start area" || A.name == "Space" || A.name == "Outside" || A.name == "?")	continue
		dat2 += "<td><a href='byond://?src=\ref[LS];toggle=1' style='background-color:[LS.on?"darkgreen":"maroon"];'>[LS.area.name]</a></td>"
		counter++
		if(counter % 4 == 0 || counter == LWs.len)
			dat+="<tr>[dat2]</tr>"
			dat2 = ""
	dat += "</TABLE></CENTER></BODY></HTML>"

	user << browse(dat, "window=breaker;size=600x450")
	onclose(user, "breaker")
	return

/obj/breaker/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/key_padlock))
		var/obj/item/weapon/key_padlock/K = I
		switch(I.icon_state)
			if("Padlock&Key")
				if(src.password != "" && src.password != K.password)
					user << "[SRED]This already has a lock.[_S]"
					return
				K.name = "small key"
				K.icon_state = "PadlockKey"
				user << "[SBLU]You lock the door.[_S]"
				src.icon_state = "breaker0"
				src.password = K.password
				playsound(src.loc, 'sound/jbsounds/key1.ogg', 50, 0)
				return
			if("PadlockKey")
				if(src.password != "" && src.password == K.password)
					if(user.a_intent == "help")
						if(icon_state == "breaker0")	icon_state = "breaker"
						else if(icon_state == "breaker") icon_state = "breaker0"
						user << "[SGRN]You [icon_state == "breaker0" ? "" : "un"]lock the breaker.[_S]"
						playsound(src.loc, 'sound/jbsounds/key1.ogg', 50, 0)
						return
					else
						K.name = "padlock & key"
						K.icon_state = "Padlock&Key"
						src.password = ""
						user << "[SGRN]You remove the lock from the door.[_S]"
						playsound(src.loc, 'sound/jbsounds/key2.ogg', 50, 0)
						icon_state = "breaker"
						return
				else
					user << "[SRED]This key won't work..![_S]"
					return

	else if (istype(I,/obj/item/weapon/pliers) || istype(I,/obj/item/weapon/lockpick)|| istype(I,/obj/item/weapon/card))
		if(src.icon_state == "breaker0" && src.password != "")
			var/chance = 0
			var/mob/living/carbon/human/H = user
			if(istype(I,/obj/item/weapon/pliers))			chance = 5
			else if(istype(I,/obj/item/weapon/lockpick))	chance = 50
			else if(istype(I,/obj/item/weapon/card))		chance = -15
			chance += (H.get_stat("INT")**(rand(15,20)/10)) / rand(10,12)

			if(!do_after(user, 20))	return
			if(prob(chance))
				H.visible_message("[SRED][H] picks the lock with [I]![_S]","[SGRN]You pick the lock with [I]![_S]")
				playsound(src.loc, 'sound/jbsounds/lockpick.ogg', 50, 0)
				src.icon_state = "breaker"
				src.password = ""
				var/obj/item/PL = new/obj/item/weapon/key_padlock(src.loc)
				PL.icon_state = "Padlock"
				PL.name = "padlock"
				PL.desc = "It's been busted open, rendering it useless.."
				return
			else
				H.visible_message("[SRED][H] fails to force the lock with [I]![_S]","[SRED]You fail to force the lock with [I].[_S]")
				playsound(src.loc, 'sound/jbsounds/key3.ogg', 50, 0)
				return
		else
			user << "[SMAG]I don't need to do that.[_S]"
			return

	else ..()

/obj/light_switch/Topic(href, href_list)
	..()
	if (href_list["toggle"])
		var/list/L = (isnoise(usr) ? world : range(1,usr))
		for(var/obj/breaker/B in L)
			src.attack_hand()
			B.attack_hand(usr)
			break

/*TEXTBOOK*/
/obj/item/weapon/textbook
	name = "textbook"
	icon = 'icons/obj/JB_books.dmi'
	icon_state = "book"
	item_state = "textbook"
	desc = "Contains all the information you will forget in a few years' time."
	dropsound = list('sound/jbsounds/drop_book.ogg')
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')

	w_class = 3.0
	throwforce = 6.0

/obj/item/weapon/textbook/New()
	..()
	for(var/I=1,I<=10,I++)
		var/obj/item/weapon/paper/P = new/obj/item/weapon/paper(src)
		P.name = "Page [I]"

/obj/item/weapon/textbook/attack_self(mob/user as mob)
	var/dat = "<HTML><HEAD><meta charset=\"utf-8\" /></HEAD>\
	<BODY><CENTER><B><A href=byond://?src=\ref[src];rename=1 style='color:black; text-decoration:none;'>[capitalize(src.name)]</A></B><BR>"
	for(var/obj/item/weapon/paper/P in src)
		dat += "<A href='?src=\ref[src];read=\ref[P]'>[P.name]</A> / \
		 <A href='?src=\ref[src];pencil=\ref[P]'>Write</A> / <A href='?src=\ref[src];remove=\ref[P]'>Rip Off</A><BR>"
	dat += "</CENTER></BODY></HTML>"
	user << browse(dat, "window=textbook;size=300x325")
	onclose(user, "textbook")
	return

/obj/item/weapon/textbook/Topic(href, href_list)
	if (usr.stat || usr.restrained())	return
	if (!isnoise(usr) && (usr.contents.Find(src) || in_range(src, usr)) )
		if (href_list["rename"])
			if (istype(usr.r_hand, /obj/item/weapon/pen) || istype(usr.l_hand, /obj/item/weapon/pen))
				var/txt = strip_html_simple(input(usr, "What do you wish to rename [src] to?", name, null) as null|text)
				txt = html_decode(copytext(txt,1,32))
				if(!txt || (!istype(usr.r_hand, /obj/item/weapon/pen) && !istype(usr.l_hand, /obj/item/weapon/pen)) || !in_range(src, usr))
					return
				usr.visible_message("[chaticon(usr)] writes <I>\"[txt]\"</I> over \icon[src] <B>[src]</B>.",\
				"[SBLU]You write \"<B>[txt]</B>\" over \icon[src] <B>[src]</B>.[_S]")
				src.name = txt
				src.attack_self(usr)
			else
				usr << "[SMAG]I need something to write with.[_S]"
		if (href_list["remove"])
			var/obj/item/P = locate(href_list["remove"])
			if (P && P.loc == src)
				P.loc = usr.loc
				usr.visible_message("<B>[usr] takes out a piece of paper from [src].</B>","[SBLU]You take out [P.name] from [src].[_S]")
				src.attack_self(usr)
				playsound(usr.loc, 'sound/jbsounds/paper_tear.ogg', 35)
		if (href_list["pencil"])
			var/obj/item/P = locate(href_list["pencil"])
			if (P && P.loc == src)
				if (istype(usr.r_hand, /obj/item/weapon/pen))		P.attackby(usr.r_hand, usr)
				else if (istype(usr.l_hand, /obj/item/weapon/pen))	P.attackby(usr.l_hand, usr)
				else												usr << "[SRED]You need a pencil![_S]"
		if (href_list["read"])
			var/obj/item/weapon/paper/P = locate(href_list["read"])
			if (P && P.loc == src)	P.examine()

	else if (isnoise(usr))
		if (href_list["rename"])
			var/txt = strip_html_simple(input(usr, "What do you wish to rename [src] to?", name, null) as null|text)
			txt = html_decode(copytext(txt,1,32))
			if(txt)
				src.name = txt
				src.attack_self(usr)
		if (href_list["remove"])
			var/obj/item/P = locate(href_list["remove"])
			if (P && P.loc == src)
				P.loc = usr.loc
				src.attack_self(usr)
				playsound(usr.loc, 'sound/jbsounds/paper_tear.ogg', 35)
		if (href_list["pencil"])
			var/obj/item/weapon/paper/P = locate(href_list["pencil"])
			if (P)	P.noise_write(usr)
		if (href_list["read"])
			var/obj/item/weapon/paper/P = locate(href_list["read"])
			if (P)	P.examine()

	return

/obj/item/weapon/textbook/attackby(obj/item/weapon/P as obj, mob/user as mob)
	if(src.loc == user || in_range(src, user))	attack_self(user)
	else if (isturf(src.loc) && (istype(P, /obj/item/weapon/zippo) || istype(P, /obj/item/clothing/mask/cigarette)))
		if(P:lit)
			var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(src.loc)
			G.name = "fire"
			G.flames = 0.0
			G.spread_chance = 3.0
			G.life = rand(15,35)
			G.burn()
			G.visible_message("[SRED]\icon[G] [src] is set on fire![_S]")
			del(src)
	return

/*CHALKBOARD*/
/obj/chalkboard
	name = "chalkboard"
	desc = ""
	//desc = "Used to deliver lies and promises of a good future."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "boardL"
	density  = 0.0
	anchored = 1.0

/obj/chalkboard/attackby(obj/item/weapon/P as obj, mob/user as mob)
	if (istype(P, /obj/item/weapon/rc/food/snacks/chalk))
		var/t = strip_html_simple(input(user, "What do you wish to write?", "[name]", null) as null|message)
		if(!t || !in_range(src, user))	return
		t = copytext(t,1,MAX_MESSAGE_LEN)
		t = dd_replacetext(t, "\n", "<BR>")
		t = dd_replacetext(t, "\[b\]", "<B>")
		t = dd_replacetext(t, "\[/b\]", "</B>")
		t = dd_replacetext(t, "\[i\]", "<I>")
		t = dd_replacetext(t, "\[/i\]", "</I>")
		t = dd_replacetext(t, "\[u\]", "<U>")
		t = dd_replacetext(t, "\[/u\]", "</U>")
		t = dd_replacetext(t, "\[sign\]", "<font face=vivaldi>[user.real_name]</font>")
		t = "<font face=calligrapher color=[P.color ? P.color : "white"] size=4>[t]</font>"
		src.desc += t
		if(icon_state in list("boardL","boardM","boardR")) icon_state += "1"
		user.visible_message("[chaticon(user)] writes on the blackboard with the [P.name].")
		playsound(src.loc, 'sound/jbsounds/chalkboard_write.ogg', 70, 0)
		log_game("[usr.ckey] wrote \"[t]\" on [src] (X.Y.Z: [src.x].[src.y].[src.z])")

	else if (istype(P, /obj/item/weapon/eraser))
		if(src.desc != "")
			src.desc = ""
			var/ending = copytext(icon_state, length(icon_state))
			if(ending == "1")	icon_state = copytext(icon_state,1,7)
			user.visible_message("[SGRN][chaticon(user)] cleaned the chalkboard with [P].[_S]")

	else if (isgrab(P))
		var/obj/item/weapon/grab/G = P
		if(G.attempt_face_slam())	return face_slam(G)
	return

/obj/chalkboard/attack_hand(mob/user as mob)
	if(user.a_intent == "hurt")
		user.visible_message("<I>[chaticon(user)] scratches the chalkboard with [his(user)] nails.</I>")
		playsound(src.loc, 'sound/jbsounds/chalkboard_nails.ogg', 70, 0)
	else
		user.visible_message("[chaticon(user)] knocks on the chalkboard.")
		playsound(src.loc, 'sound/jbsounds/chalkboard_knock.ogg', 70, 0)

/obj/chalkboard/examine()
	if(!usr.blinded)
		usr << browse("<HTML><HEAD><TITLE>[name]</TITLE><META CHARSET='utf-8'></HEAD>\
		<BODY BGCOLOR=\"#006600\"><TT>[desc]</TT></BODY></HTML>", "window=[name];size=550x300")
		onclose(usr, "[src.name]")
		return 1

/*CHALK*/
/obj/item/weapon/rc/food/snacks/chalk
	name = "chalk"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "chalk"
	slot_flags = SLOT_EARS

	w_class = 1
	throwforce = 10.0

	New()
		..()
		if(prob(45))	color = pick("#66CCFF","#FF9966","#FFFF66","#CC0000","#FFFF66","#FF6699")

/*CHALK ERASER*/
/obj/item/weapon/eraser
	name = "eraser"
	desc = "Dusty and filled with chalk, just looking at it makes your eyes water."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "eraser"
	dropsound = list('sound/jbsounds/drop_wood.ogg')
	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')

	w_class = 3
	throwforce = 8.0

/*SINK*/
/obj/sink
	name = "sink"
	icon = 'icons/turf/JB1.dmi'
	icon_state = "sink3"
	desc = "Slightly leaky, the Janitor hasn't been focusing on his job."
	density = 1
	anchored = 1.0

/obj/sink/New()
	var/datum/reagents/R = new/datum/reagents(250)
	src.reagents = R
	R.my_atom = src
	R.add_reagent("water", 200)

/obj/sink/attack_hand(mob/user as mob)
	if(!src.reagents.total_volume)
		user << "[SRED]The sink is empty.[_S]"
		return
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/G = null

		if(!(H.zone_sel.selecting in list("mouth","head","l_hand","r_hand","l_foot","r_foot")))	return
		else
			playsound(src.loc, 'sound/jbsounds/sink.ogg', 60)
			if(!do_after(H, 60))	return

		if(H.zone_sel.selecting == "mouth")
			if(H.wear_mask)
				if(istype(H.wear_mask,/obj/item/clothing/mask/blood))
					H << "[SGRN]You wash the blood off your lips.[_S]"
					G = H.wear_mask
				else	H << "[SMAG]I should take [H.wear_mask] off first.[_S]"
			else
				H << "[SBLU]You drink from [src].[_S]"
				src.reagents.trans_to(H, 5)

		else if(H.zone_sel.selecting == "head")
			H << "[SGRN]You wash your face.[_S]"

		else if(H.zone_sel.selecting == "l_hand")
			if(H.l_glove)
				if(istype(H.l_glove,/obj/item/clothing/gloves/blood))
					H << "[SGRN]You wash the blood off your left hand.[_S]"
					G = H.l_glove
				else	H << "[SMAG]I should take my glove off first.[_S]"
			else		H << "[SGRN]You wash your left hand.[_S]"

		else if(H.zone_sel.selecting == "r_hand")
			if(H.r_glove)
				if(istype(H.r_glove,/obj/item/clothing/gloves/blood))
					H << "[SGRN]You wash the blood off your right hand.[_S]"
					G = H.r_glove
				else	H << "[SMAG]I should take my glove off first.[_S]"
			else		H << "[SGRN]You wash your right hand.[_S]"

		else if(H.zone_sel.selecting == "l_foot")
			if(H.l_shoe || H.l_sock)
				if(istype(H.l_shoe,/obj/item/clothing/shoes/blood) && !H.l_sock)
					H << "[SGRN]You wash the blood off your left foot.[_S]"
					G = H.l_shoe
				else	H << "[SMAG]I should take my shoes off first.[_S]"
			else		H << "[SGRN]You wash your left foot.[_S]"

		else if(H.zone_sel.selecting == "r_foot")
			if(H.r_shoe || H.r_sock)
				if(istype(H.r_shoe,/obj/item/clothing/shoes/blood) && !H.r_sock)
					H << "[SGRN]You wash the blood off your right foot.[_S]"
					G = H.r_shoe
				else	H << "[SMAG]I should take my shoes off first.[_S]"
			else		H << "[SGRN]You wash your right foot.[_S]"

		if(G)
			src.reagents.remove_any(15)
			H.drop_from_slot(G)
			del(G)

/obj/sink/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if (istype(W, /obj/item/weapon/soap))
		..()
		return
	if (istype(W, /obj/item/weapon/rc))
		if(user.a_intent == "help") //fill from sink
			if(W.reagents.total_volume >= W.reagents.maximum_volume)
				user << "[SRED][W] is full.[_S]"
				return
			if(!src.reagents.total_volume)
				user << "[SRED]The sink is empty.[_S]"
				return
			playsound(src.loc, 'sound/jbsounds/sink_fill.ogg', 80)
			user << "[SBLU]You fill [W] from [src].[_S]"
			src.reagents.trans_to(W, 10)
		else //empty into sink
			if(src.reagents.total_volume >= src.reagents.maximum_volume)
				user << "[SRED][src] is full.[_S]"
				return
			playsound(src.loc, 'sound/jbsounds/sink_pour.ogg', 80)
			user << "[SRED]You spill the fluids into the sink.[_S]"
			if(!src.icon_state == "sink3")	W.reagents.trans_to(src, 10)	//if not a bathroom sink, reagents go in
			else							W.reagents.remove_any(10)		//if bathroom sink, reagents go down drain
	else if (user.a_intent == "help")
		if(!src.reagents.total_volume)
			user << "[SRED]The sink is empty.[_S]"
			return

		var/has_soap = 0 //user has soap
		var/req_soap = 0 //item needs soap to be washed

		if(istype(W, /obj/item/clothing) || W.flags & SOCK || W.flags & HAND)	req_soap = 1
		if(istype(W, /obj/item/clothing/suit/apron))							req_soap = 0

		if(req_soap)
			if (user.hands.dir == SOUTH) //left hand active, check for soap in right hand
				if(user.r_hand && istype(user.r_hand, /obj/item/weapon/soap))	has_soap = 1
			else if(user.hands.dir == NORTH)
				if(user.l_hand && istype(user.l_hand, /obj/item/weapon/soap))	has_soap = 1
			if(has_soap)
				user << "[SGRN]You clean [W] with the soap.[_S]"
				playsound(src.loc, 'sound/jbsounds/sink_wash.ogg', 80)
				W.clean_blood()
				src.reagents.remove_any(15)
			else	user << "[SRED]You need soap to clean [W].[_S]"
		else
			user << "[SGRN]You clean [W].[_S]"
			playsound(src.loc, 'sound/jbsounds/sink_wash.ogg', 80)
			W.clean_blood()
			src.reagents.remove_any(15)

	else	..()
	return

/*SOAP*/
/obj/item/weapon/soap
	name = "bar soap"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "soap"
	desc = "God, you know it's hard to keep the fighting clean."
	hitsound = list('sound/jbsounds/atk_tap.ogg')

	w_class = 3.0
	throwforce = 7.0
	throw_speed = 4

/obj/item/weapon/soap/HasEntered(AM as mob|obj)
	if (istype(AM, /mob/living/carbon))
		var/mob/M =	AM
		M.pulling = null
		M << "[SBLU]You slipped on the [src.name]![_S]"
		playsound(src.loc, 'sound/effects/slip.ogg', 50, 1, -3)
		M.Weaken(rand(4,8))

/obj/item/weapon/soap/afterattack(atom/target, mob/user as mob)
	if(user.client && (target in user.client.screen))
		user << "[SRED]You need to take that [target.name] off before cleaning it.[_S]"
	else if(istype(target, /obj/item/clothing) || target.flags & SOCK || target.flags & HAND) //from sink/attack_hand
		user << "[SRED]You need to running water to wash that.[_S]"
	else if(istype(target,/obj/decal/cleanable) && !(istype(target,/obj/decal/cleanable/blood)))
		user.visible_message("[SBLU][user] scrubs the [target.name] out.[_S]","[SGRN]You scrub \the [target.name] out.[_S]")
		del(target)
	else
		if(ishuman(target))	return
		user.visible_message("[SBLU][user] cleans the [target.name].[_S]","[SGRN]You clean \the [target.name].[_S]")
		target.clean_blood()
		if(isturf(target))
			for(var/I in target.overlays)
				if(I:name == "stain")
					target.overlays.Remove(I)
					break
	return

/obj/item/weapon/soap/attack(mob/target as mob, mob/user as mob, def_zone, params)
	if(ishuman(target) && user.a_intent == "help" && user.zone_sel)
		var/t = user.zone_sel.selecting
		if(t in list("head","eyes","mouth"))	t = "face"

		if(!target.is_covered(t))
			var/mob/living/carbon/human/H = target

			if(H.organs_written[t] || (H.organs_written["head"] && t == "face"))
				var/obj/sink/S = locate(/obj/sink) in view(1, user)

				if(S)
					if(!S.reagents.total_volume)
						user << "[SRED]The sink is empty.[_S]"
						return

					user << "[SBLU]You begin cleaning [user == H ? "your" : chaticon(H) + "'s"] [parse_zone(t)] with [chaticon(src)].[_S]"
					playsound(S.loc, 'sound/jbsounds/sink.ogg', 60)

					if(!do_mob(user, H, 60))	return

					user.visible_message("[SGRN][chaticon(user)] cleans [user == H ? his(H) : chaticon(H) + "'s"] [parse_zone(t)] with \
					[chaticon(src)].[_S]")
					H.organs_written.Remove(t == "face" ? "head" : t)
					S.reagents.remove_any(20)

				else	user << "[SMAG]I need running water for that![_S]"
			else if(user.zone_sel.selecting == "mouth")	user.visible_message("[SRED][chaticon(user)] washes [chaticon(H)]'s mouth out \
			with soap![_S]")
			else	user << "[SSEX][chaticon(user)] cleans [user == H ? himself(H) : chaticon(H)] with [chaticon(src)]![_S]"
		else
			if(user == target)	user << "[SMAG]My <B>[parse_zone(t)]</B> is covered.[_S]"
			else				user << "[SRED][capitalize(his(target))] <B>[parse_zone(t)]</B> is covered.[_S]"
		return

	..()

/*KEYS*/
/obj/item/weapon/key_padlock
	name = "padlock & key"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "Padlock&Key"
	item_state = "plock"
	w_class = 1.0
	var/password = ""
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	hitsound = list('sound/jbsounds/atk_tap.ogg')

	throwforce = 7.0

/obj/item/weapon/key_padlock/New()
	..()
	var/list/letters = list("J","B","H","I","G","H","j","b","h","i","g","h")
	var/new_pass = ""
	var/I
	for(I=0,I<6,I++)
		var/letter = pick(letters)
		new_pass = "[new_pass][letter]"
		letters.Remove(letter)
	password = new_pass

/obj/item/weapon/key_padlock/examine()
	if(..())
		if(icon_state != "Padlock") usr << "The key's engraving reads: \"[password]\"."
		return 1

/*GUM*/
/obj/item/clothing/mask/gum
	name = "gum"
	icon_state = "gum"
	desc = "The shape is quite odd..."
	w_class = 1.0
	force = 0.0

/obj/item/clothing/mask/gum/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M) && M == user && !M.wear_mask)
		var/mob/living/carbon/human/H = M
		H.db_click("Face")
		return
	..()

/*TOILET*/
/obj/landmark/flushed
	name = "Flush"
	New()
		invisibility = 101
		mouse_opacity = 0
		alpha = 0
		return

/obj/container/toilet
	name = "toilet"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "toilet"
	desc = "Can flush down anything you can splash into it."
	density = 0
	max_w_class = 1.0
	open_sound = null
	close_sound = null

/obj/container/toilet/attack_hand(mob/user as mob)
	if(icon_state == "urinal")	return
	if(icon_state == "toilet0")
		icon_state = "toilet"
		playsound(src.loc, 'sound/jbsounds/closet_open.ogg', 50, 0)
	else if(icon_state == "toilet")
		icon_state = "toilet0"
		playsound(src.loc, 'sound/jbsounds/closet_close.ogg', 50, 0)
		src.close(user)
	return

/obj/container/toilet/attackby(obj/item/weapon/W, mob/user)
	if(icon_state == "toilet0")
		user << "[SMAG]It's closed! I'd have to open it first.[_S]"
		return
	if(isgrab(W))
		var/obj/item/weapon/grab/G = W
		if(G.affecting && ishuman(G.affecting))
			var/mob/living/carbon/human/H = G.affecting
			if(user.zone_sel.selecting != "head")
				user << "[SMAG]I can't fit that in there![_S]"
				return
			if(user.a_intent == "hurt")
				var/organ = H.organs[ran_zone("head")]
				if (istype(organ, /datum/organ/external))
					var/datum/organ/external/temp = organ
					temp.take_damage(rand(4,9) - floor(rand(1,H.get_stat("HEC")) / 3.5))
					H.visible_message("[SRED][G.assailant] slams [H]'s head on [src]![_S]")
			else
				H.visible_message("[SRED][G.assailant] swirlies [H]![_S]")
				playsound(src.loc, 'sound/jbsounds/swirly.ogg', 50, 0)
				H.oxyloss += rand(3,8) - ceil(rand(1,H.get_stat("STA"))/2)
				H.loc = src.loc
			H.UpdateDamageIcon()
			H.updatehealth()
	else ..()

/obj/container/toilet/verb/Flush()
	set src in oview(1)
	if(icon_state == "urinal")	return
	src.close(usr)
	if(icon_state == "toilet1")
		usr << "[SMAG]I don't want to waste the water![_S]"
		return
	if(icon_state == "toilet0")	return

	var/turf/location
	var/obj/landmark/X = locate(/obj/landmark/flushed) in world
	if(X)	location = X.loc
	else	location = locate(30,31,1)

	usr.visible_message("[SBLU][usr] flushes [src].[_S]","[SBLU]You flush [src].[_S]")
	playsound(src.loc, 'sound/jbsounds/toilet_flush.ogg', 80, 0)
	for(var/obj/item/I in contents)
		src.visible_message("[SRED]<I>\icon[I][I] gets flushed down!</I>[_S]")
		I.loc = location
		if(prob(95))	step(I,pick(alldirs))
	icon_state = "toilet1"
	spawn(35)
		icon_state = "toilet"

// MIRRORS
/obj/mirror
	name = "mirror"
	desc = "You look like you've been dead for years."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "mirror"
	density = 0
	anchored = 1
	vis_flags = VIS_HIDE
	pixel_y = 48
	var/shattered = 0
	var/obj/reflection/rf = null

/obj/mirror/New()
	..()
	rf = new(loc)
	rf.setup_visuals(src)
	rf.process()

/obj/mirror/attackby(obj/item/weapon/W as obj, mob/user as mob)
	..()
	if(ishuman(user) && src.icon_state != "mirror_shattered" && ishuman(user))
		var/mob/living/carbon/human/H = user
		shake_animation(src)
		src.icon_state = "mirror_shattered"
		src.desc = "Or, it was."
		playsound(src.loc, 'sound/jbsounds/window_break.ogg', 60)

		del(rf)

		H.denpa_up(0.8, 1)
		H.denpa_surprise()
		for(var/A in stats)	H.stat_alt(A, rand(-6,-4), 9000)
	return

/obj/reflection
	appearance_flags = KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE
	layer = 9
	mouse_opacity = 0
	vis_flags = VIS_HIDE
	var/obj/mirror/mirror

/obj/reflection/proc/setup_visuals(target)
	mirror = target
	set_pix_x_y(mirror.pixel_x, mirror.pixel_y)
	spawn(10)	update_mirror_filters()

/obj/reflection/proc/update_mirror_filters()
	filters = null
	vis_contents = null
	if(!mirror)	return
	var/matrix/M = matrix()
	M.Scale(-1, 1)
	color = list(1,0,0,0,
				 0,1,0,0,
				 0,0,1,0,
				 0,0,0,1,
				 0.3125,0.3125,0.3125,0)
	transform = M
	alpha = 192
	filters += filter("type" = "alpha", "icon" = icon('icons/obj/JB_objs.dmi', "mirror_mask"), "x" = 0, "y" = 0)
	vis_contents += mirror.loc

/obj/reflection/proc/process()
	if(src)
		for(var/mob/living/carbon/human/H in mirror.loc)
			src.dir = turn(H.dir, 180)
			break
		spawn(1)	process()

/mob/living/carbon/human/vis_flags = VIS_INHERIT_DIR
// MIRRORS END

/*Warp*/
/obj/landmark/warp
	name = "Warp"
	var/message
	var/force_move
	var/turf/tele_to

/obj/landmark/warp/New()
	invisibility = 101
	return

/obj/landmark/warp/HasEntered(AM as mob|obj)
	var/atom/movable/AM2
	var/atom/movable/AM3
	if(istype(AM,/mob/living))
		var/mob/M =	AM
		if(M.pulling && istype(M.pulling,/atom/movable)) AM2 = M.pulling

		for(var/obj/item/weapon/grab/G in M)
			if(AM3)	 break
			if(G.affecting && ismob(G.affecting))	AM3 = G.affecting
	warp_atom(AM)
	if(AM2)	warp_atom(AM2)
	if(AM3)	warp_atom(AM3)

/obj/landmark/warp/proc/warp_atom(atom/movable/M as mob|obj)
	if(!tele_to)
		for(var/obj/landmark/warp/W in world)
			if(W == src) continue
			if(W.tag == tag)
				tele_to = W.loc
				break

	if(!force_move)	force_move = (z % 2 == 0) ? NORTH : SOUTH
	if(message)	M << message
	if(tele_to)	M.loc = (force_move) ? get_step(tele_to, force_move) : tele_to
	if(ismob(M) && M:flash)
		if(isarea(tele_to.loc))	tele_to.loc.Entered(M)
		M << sound('sound/jbsounds/stairs.ogg',volume=60, channel=C_STAIRS)
		flick("stairs",M:flash)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			H.stair_d = 1.0
			H.update_canmove()
			spawn(13)
				H.stair_d = 0.0
				H.update_canmove()

/*Defenestrator*/
/obj/landmark/fall
	name = "Defenestrator"
	var/turf/tele_to
	var/list/coord_offsets = list(0, 0, -1)

/obj/landmark/fall/New()
	invisibility = 101

	switch(name)
		if("Defenestrator")		coord_offsets[2] = rand(3,7)
		if("DefenestratorSCR")	coord_offsets[1] = rand(-8,-10)
		if("Pool")
			coord_offsets[1] = -6
			coord_offsets[2] = rand(10,13)
	return

/obj/landmark/fall/HasEntered(AM as mob|obj)
	var/mob/living/carbon/human/H = null
	if(ishuman(AM))
		H = AM
		if(H.pulling) H.pulling = null
		for(var/obj/item/weapon/grab/G in H)	H.drop_from_slot(G)
	else if(!isobj(AM))	return

	var/atom/movable/A = AM
	if(!tele_to)	tele_to = locate(x + coord_offsets[1], y + coord_offsets[2], z + coord_offsets[3])
	if(isturf(tele_to))
		playsound(src.loc, 'sound/jbsounds/throw.ogg', 80, 0)
		if(!istype(A,/obj/item/weapon/shard))	src.loc.visible_message("[SRED]<I>[chaticon(A)] flies out the window!</I>[_S]")
		A.loc = tele_to
		A.loc.Entered(A, src.loc)
		shake_animation(A)
		if(H)
			if(prob(H.get_stat("HEC")))
				H.visible_message("[SGRN][chaticon(H)] swiftly lands on [his(H)] feet.[_S]")
				src.loc.visible_message("[SGRN][chaticon(H)] swiftly lands on [his(H)] feet.[_S]")
				return

			var/dmg = (rand(6,18)) - rand(1,floor(H.get_stat("STA")/2))
			H.Weaken(dmg)
			playsound(H.loc, "slam", 80, 1)

			for(var/O in list("l_foot","r_foot","l_leg","r_leg"))
				if(H.organs[O])
					var/datum/organ/external/lf = H.organs[O]
					dmg = (rand(6,18)) - rand(1,floor(H.get_stat("STA")/2))
					lf.take_damage(dmg, 0)
					H.UpdateDamageIcon()
					H.updatehealth()

/*MAP BLOCKER*/
/obj/landmark/block
	icon_state = "x"
	name = ""
	mouse_opacity = 0
	density = 1
	opacity = 0

/*Unpowered doors*/

/obj/machinery/door/unpowered
	icon = 'icons/obj/JB_door_sliding.dmi'
	name = "door"
	icon_state = "door1"
	desc = "A temporary shelter found everywhere."
	opacity = 1
	density = 1
	var/password = ""

/obj/machinery/door/unpowered/attack_hand(mob/user as mob)
	user.friendly_approach(src)
	if(user.a_intent == "hurt" && ticker && ticker.round_special == "Shounen High" && !operating && !(locate(/obj/barricade) in loc))
		if(density && locked && password != "")
			playsound(loc, "punch", 85, 0)
			visible_message("[SRED]<B><I>BANG</I></B>[_S]")
			shake_animation(src)
			if(prob(rand(9,15)))
				src.locked = 0.0
				src.password = ""
				var/obj/item/PL = new/obj/item/weapon/key_padlock(src.loc)
				PL.icon_state = "Padlock"
				PL.name = "padlock"
				PL.desc = "It's been busted open, rendering it useless.."
				return
			return

	if(istype(src,/obj/machinery/door/unpowered/freezer) && ishuman(user) && !src.locked)
		..()
		var/mob/living/carbon/human/H = user
		if(!src.density && istype(H.wear_suit, /obj/item/clothing/suit/teksuit))
			src.locked = 1.0
			user << "[SRED]<B><I>You lock [chaticon(src)] open with your TEK-suit.</I></B>[_S]"
		return

	return src.attackby(null, user)

/obj/machinery/door/unpowered/attackby(obj/item/I as obj, mob/user as mob, params)
	if (src.operating)	return

	if(locate(/obj/barricade) in src.loc)
		playsound(src.loc, 'sound/jbsounds/key3.ogg', 50, 0)
		return

	if (istype(I,/obj/item/weapon/key_padlock) && src.density && !istype(src,/obj/machinery/door/unpowered/freezer))
		var/obj/item/weapon/key_padlock/K = I
		switch(I.icon_state)
			if("Padlock&Key")
				if(src.password != "" && src.password != K.password)
					user << "[SRED]This door already has a lock.[_S]"
					return
				K.name = "small key"
				K.icon_state = "PadlockKey"
				user << "[SBLU]You lock the door.[_S]"
				src.locked = 1
				src.password = K.password
				playsound(src.loc, 'sound/jbsounds/key1.ogg', 50, 0)
				return
			if("PadlockKey")
				if(src.password != "" && src.password == K.password)
					if(user.a_intent == "help")
						src.locked = !locked
						user << "[SGRN]You [locked ? "" : "un"]lock the door.[_S]"
						playsound(src.loc, 'sound/jbsounds/key1.ogg', 50, 0)
						return
					else
						K.name = "padlock & key"
						K.icon_state = "Padlock&Key"
						src.password = ""
						user << "[SGRN]You remove the lock from the door.[_S]"
						playsound(src.loc, 'sound/jbsounds/key2.ogg', 50, 0)
						src.locked = 0
						return
				else
					user << "[SMAG]This key won't work..![_S]"
					return

	else if (istype(I,/obj/item/weapon/pliers) || istype(I,/obj/item/weapon/lockpick) || istype(I,/obj/item/weapon/card))
		if(!src.density || istype(src,/obj/machinery/door/unpowered/freezer) || !iscarbon(user))	return
		if(src.locked && src.password != "")
			var/chance = 0
			var/mob/living/carbon/human/H = user
			if(istype(I,/obj/item/weapon/pliers))
				if(I.icon_state == "pliers_broken")
					H << "[SMAG]The pliers are broken![_S]"
					return
				else										chance = 5
			else if(istype(I,/obj/item/weapon/lockpick))	chance = 50
			else if(istype(I,/obj/item/weapon/card))		chance = -15
			chance += (H.get_stat("INT")**(rand(15,20)/10)) / rand(10,12)

			if(!do_after(user, 20))	return
			if(prob(chance))
				H.visible_message("[SRED][H] picks the lock with [I]![_S]","[SGRN]You pick the lock with [I]![_S]")
				playsound(src.loc, 'sound/jbsounds/lockpick.ogg', 50, 0)
				src.locked = 0.0
				src.password = ""
				var/obj/item/PL = new/obj/item/weapon/key_padlock(src.loc)
				PL.icon_state = "Padlock"
				PL.name = "padlock"
				PL.desc = "It's been busted open, rendering it useless.."
				if(istype(I,/obj/item/weapon/pliers))
					I.name = "broken pliers"
					I.icon_state = "pliers_broken"
				return
			else
				H.visible_message("[SRED][H] fails to force the lock with [I]![_S]","[SRED]You fail to force the lock with [I].[_S]")
				playsound(src.loc, 'sound/jbsounds/key3.ogg', 50, 0)
				return
		else
			user << "[SMAG]I don't need to do that.[_S]"
			return

	else if (istype(I,/obj/item/weapon/twohanded/plank) && I.icon_state == "plank_nails" && !istype(src,/obj/machinery/door/unpowered/freezer))
		var/has_hammer = 0
		if (user.hands.dir == SOUTH)
			if(user.r_hand && istype(user.r_hand, /obj/item/weapon/hammer))	has_hammer = 1
		else if(user.hands.dir == NORTH)
			if(user.l_hand && istype(user.l_hand, /obj/item/weapon/hammer))	has_hammer = 1

		if(!has_hammer)
			user << "[SRED]You need a hammer to barricade [src].[_S]"
			return

		if(do_after(user, 80))
			new/obj/barricade(get_turf(src))
			src.visible_message("<B>[chaticon(user)] barricades [chaticon(src)].</B>")
			user.drop_from_slot(I)
			del(I)
		return

	else if (istype(I,/obj/item/weapon/handcuffs/tape) && density && opacity && !istype(src,/obj/machinery/door/unpowered/freezer))
		if(!do_after(user, 50))	return
		var/obj/TD = new/obj/decal/tape_door(get_turf(src))
		if(src.icon == 'icons/obj/JB_door_normal.dmi')	TD.pixel_x = 24
		src.visible_message("<B>[user] rolls a piece of tape over [src].</B>")
		user.drop_from_slot(I)
		del(I)
		return

	else if (istype(I,/obj/item/weapon/twohanded/axe) && !istype(src,/obj/machinery/door/unpowered/freezer))
		if(!ishuman(user))	return
		var/mob/living/carbon/human/H = user
		H.approach_animation(src)
		src.atk_anim(I, params)
		if(prob(I.force+H.get_stat("POW")))
			H.visible_message("[SRED][chaticon(H)] breaks down [src]![_S]")
			playsound(src.loc, 'sound/jbsounds/door_axe.ogg', 80, 0)
			playsound(src.loc, 'sound/jbsounds/bodyslam4.ogg', 80, 0)
			del(src)
			return
		else
			shake_animation(src)
			src.visible_message("[SRED]<B><I><FONT SIZE=[rand(3,6)]>WHAM</FONT></I></B>[_S]")
			playsound(src.loc, 'sound/jbsounds/door_axe.ogg', 80, 0)
		return

	else if (istype(I,/obj/item/weapon/twohanded/chainsaw) && I.force && !istype(src,/obj/machinery/door/unpowered/freezer))
		if(!ishuman(user))	return
		var/mob/living/carbon/human/H = user
		H.approach_animation(src)
		src.atk_anim(I, params)
		shake_animation(src)
		H.visible_message("[SRED][chaticon(H)] is trying to chainsaw [src]![_S]")
		src.visible_message("[SRED]<B><I><FONT SIZE=[rand(3,6)]>BZZZZZZZZZZ BZZZZZZZZZZZ</FONT></I></B>[_S]")
		playsound(src.loc, 'sound/jbsounds/chainsaw_attack.ogg', 80, 0)
		if(!do_after(H,120))	return
		if(!I.force)			return
		if(prob(85+H.get_stat("POW")))
			H.visible_message("[SRED][chaticon(H)] saws down [src]![_S]")
			playsound(src.loc, 'sound/jbsounds/chainsaw_attack.ogg', 80, 0)
			playsound(src.loc, 'sound/jbsounds/bodyslam4.ogg', 80, 0)
			del(src)
			return
		else
			H.visible_message("[SRED]<B>[chaticon(H)]'s hand slips, making [I] bounce back violently!</B>[_S]")
			H.loc.add_blood(H)
			shake_animation(H)
			playsound(src.loc, 'sound/jbsounds/chainsaw_attack.ogg', 80, 0)
			if(H.organs["chest"])
				var/datum/organ/external/C = H.organs["chest"]
				C.take_damage(rand(10,25), 0)
				H.UpdateDamageIcon()
				H.updatehealth()
		return

	else if (istype(I,/obj/item/weapon/rc/glass/bucket))
		if(!ishuman(user))	return
		var/mob/living/carbon/human/H = user
		var/turf/T = get_step(src,NORTH)

		H.approach_animation(src)

		if(!locate(/obj/wall_transparent) in T)
			H << "[SMAG]I can't fit the bucket there![_S]"
			return

		if(locate(/obj/item/weapon/rc/glass/bucket) in T)
			H << "[SMAG]Maybe one bucket is enough.[_S]"
			return

		H.drop_from_slot(I)
		I.loc = T
		I.set_pix_x_y(-8, -1)
		return

	else if (istype(I,/obj/item/weapon/twohanded/crowbar))
		if(!src.density || istype(src,/obj/machinery/door/unpowered/freezer) || !ishuman(user))	return
		if(src.locked && src.password != "")
			var/mob/living/carbon/human/H = user
			var/chance = 20 + (H.get_stat("POW") ** (rand(15,20)/10) / rand(10,12) )

			H.approach_animation(src)
			if(I.hitsound.len)	playsound(src.loc, pick(I.hitsound), 50)

			if(prob(chance))
				H.visible_message("[SRED][H] breaks the lock with [I]![_S]","[SGRN]You break the lock with [I]![_S]")

				src.locked = 0.0
				src.password = ""
				src.open()

				var/obj/item/PL = new/obj/item/weapon/key_padlock(src.loc)
				PL.icon_state = "Padlock"
				PL.name = "padlock"
				PL.desc = "It's been busted open, rendering it useless.."

			else
				H.visible_message("[SRED][H] fails to force the lock with [I]![_S]","[SRED]You fail to force the lock with [I].[_S]")
				return
		else
			user << "[SMAG]I don't need to do that.[_S]"
			return
		return

	if (src.locked)
		user << "[SRED]The [src.name] is locked.[_S]"
		return
	if (src.density)	open()
	else				close()
	return

/obj/machinery/door/unpowered/MouseDrop_T(atom/movable/O as mob|obj, mob/user as mob)
	if (O == user && !src.overlays.len && !(!istype(user, /mob/living) || get_dist(src, user) > 1 || user.restrained() || usr.stat))
		user.approach_animation(src)
		src.visible_message("\icon[src] *knock knock*")
		playsound(src.loc, 'sound/jbsounds/door_knock.ogg', 65, 0)
		src.overlays += /obj/overlay/door_knock
		spawn(20)	src.overlays -= /obj/overlay/door_knock
	return

/obj/machinery/door/unpowered/MouseDrop(over_object)
	..()
	if(ishuman(over_object) && in_range(over_object, src) && (get_dir(src,over_object) in cardinal) )
		var/mob/living/carbon/human/H = over_object
		if(H.stat || !H.client || H.machine || !src.density)	return
		H.machine = src
		H.visible_message("[SRED][chaticon(H)] places [his(H)] ear against [chaticon(src)].[_S]",\
		"[SBLU]You place your ear against [chaticon(src)].[_S]")
		return

/obj/machinery/door/unpowered/freezer
	name = "Freezer Door"
	icon = 'icons/obj/JB_door_freezer.dmi'
	sliding = 0
	var/lock_dir = EAST
	var/lock_chance = 10
	var/mob/last_locker = null

/obj/machinery/door/unpowered/freezer/verb/Lock()
	set src in oview(1)
	if(!src.density)	return
	if(get_dir(src,usr) in list(lock_dir,turn(lock_dir,45),turn(lock_dir,-45)))
		src.locked = !locked
		src.last_locker = usr
		usr << "[SRED]You [locked ? "" : "un"]lock the [src].[_S]"
	else
		usr << "[SRED]<I>I-It's stuck!</I>[_S]"

/obj/machinery/door/unpowered/freezer/Uncrossed(atom/movable/O)
	if(ishuman(O) && get_dir(src,O) == turn(lock_dir, 180) && !src.locked)
		close()
		if(prob(lock_chance))
			locked = 1
			last_locker = null
	..()


/obj/item/weapon/rc/glass/bucket/HasEntered(AM as mob|obj)
	if (ishuman(AM) && (pixel_x == -8 && pixel_y == -1))
		var/mob/living/carbon/human/H = AM
		var/turf/T = get_turf(H)
		set_pix_x_y(0, 0)
		H.stunned += 2
		if(reagents.reagent_list.len)
			src.visible_message("[chaticon(src)] falls onto [chaticon(H)]'s head, spilling its contents!")
			playsound(src.loc, 'sound/jbsounds/bucketsplash.ogg', 75)
			src.reagents.reaction(T,1,reagents.total_volume) //1= TOUCH
			src.reagents.reaction(H,1,reagents.total_volume) //1= TOUCH
			src.reagents.clear_reagents()
		else
			src.visible_message("[chaticon(src)] falls onto [chaticon(H)]'s head!")
			playsound(src.loc, 'sound/jbsounds/bucketdrop.ogg', 75)
		return
	..()

/obj/item/weapon/rc/glass/bucket/attack_hand(mob/user as mob)
	if(ishuman(user) && istype(loc,/turf) && (pixel_x == -8 && pixel_y == -1))
		var/mob/living/carbon/human/H = user
		if(prob(85+H.get_stat("HEC")))
			set_pix_x_y(0, 0)
			user << "You manage to retrieve [src] safely."
			..()
		else
			src.HasEntered(H)
		return
	..()

/*JERRYCAN*/
/obj/item/weapon/rc/ketchup/jerrycan
	name = "jerrycan"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "jerrycan"
	desc = "Bet you can't chug it."
	reagent_size_initial = 50
	chemicals_to_add = list("gasoline"=50)

/obj/machinery/gasoline
	name = "gasoline spill"
	desc = "Burns like hell, smells like bliss."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "gasoline"
	anchored = 1
	density = 0
	layer = 2.1
	var/burning = 0.0
	var/life = 60
	var/spread_chance = 10.0
	var/flames = 10.0

/obj/machinery/gasoline/process()
	if(burning)
		if(prob(90))	burning--
		if(!burning)
			del(src)
			return

		for(var/obj/item/weapon/W in range(1,src))
			if(istype(W,/obj/item/weapon/textbook) || istype(W,/obj/item/weapon/paper))
				var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(W.loc)
				G.name = src.name
				G.flames = src.flames
				G.spread_chance = src.spread_chance
				G.burn()
				del(W)

		for(var/obj/machinery/gasoline/G in orange(1,src))
			if(G && !G.burning)
				G.burn()
				break

		for(var/mob/living/carbon/human/H in range(1,src))
			if(H.mind && H.mind.special_role == "Sleeper")	continue
			if(H.loc == src.loc)	H.flammable += src.flames

			if(prob(80))
				var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_hand", "r_hand", "l_leg", "r_leg", "l_foot", "r_foot",\
				"head","head","head","head","chest","chest","chest","chest","l_hand","l_hand","l_hand","r_hand","r_hand","r_hand")

				if(H.organs[dam_zone])
					var/datum/organ/external/chest = H.organs[dam_zone]
					chest.take_damage(0, rand(2,8))
					H.UpdateDamageIcon()
					H.updatehealth()

			if(H && H.flammable && !H.on_fire)
				H.on_fire = 1
				break

		for(var/obj/O in range(1,src))
			if(!flames && O.density)	continue
			if(istype(O,/obj/stool/chair) || istype(O,/obj/decal/bush) || istype(O,/obj/decal/flowers) || istype(O,/obj/container/classdesk)\
|| istype(O,/obj/machinery/door/unpowered) || istype(O,/obj/container/getabako) || (istype(O,/obj/item) && O.loc == src.loc))
				if(prob(spread_chance) && !istype(O.loc,/turf/unsimulated/void/gothrough) && !istype(O.loc,/turf/unsimulated/floor/pool))
					if(!locate(/obj/decal/cleanable/scorched_turf) in O.loc)	new/obj/decal/cleanable/scorched_turf(O.loc)
					new/obj/decal/cleanable/molten_item(O.loc)
					del(O)
					break

		if(prob(spread_chance))
			var/turf/T = get_step(src,pick(cardinal))
			var/obj/landmark/warp/W = locate(/obj/landmark/warp) in T
			if(isturf(T) && W && W.tele_to && isturf(W.tele_to))	T = W.tele_to
			if(T && !T.density && !istype(T,/turf/unsimulated/void/gothrough) && !istype(T,/turf/unsimulated/floor/pool) && \
			(!locate(/obj/machinery/gasoline) in T) && (!locate(/obj/window) in T))
				var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(T)
				G.name = src.name
				G.flames = src.flames
				G.spread_chance = src.spread_chance
				G.burn()

	else
		var/ignitable = 0.0

		for(var/obj/item/weapon/zippo/Z in range(1,src))			if(Z.lit)	ignitable++
		for(var/obj/item/clothing/mask/cigarette/C in range(1,src))	if(C.lit)	ignitable++
		for(var/obj/effects/sparks/S in range(1,src))	ignitable++

		if(ignitable)
			src.burn()
			src.visible_message("[SRED]\icon[src] [src] catches fire![_S]")
		else
			if(prob(85))	src.life--
			if(!life)
				del(src)
				return

/obj/machinery/gasoline/proc/burn()
	if(!burning)
		set_light(8, 3, LIGHT_COLOR_RED)
		layer = 3
		src.icon_state = "gasolineburning"
		src.dir = pick(cardinal)
		burning += rand(15,45)
		if(!locate(/obj/decal/cleanable/scorched_turf) in loc)	new/obj/decal/cleanable/scorched_turf(loc)

/obj/machinery/gasoline/HasEntered(AM as mob|obj)
	if (ishuman(AM) && src.flames)
		var/mob/living/carbon/human/H = AM
		if(H.mind && H.mind.special_role == "Sleeper")	return
		playsound(H.loc, 'sound/jbsounds/H/fuck1.ogg', 60, 0)
		H.flammable += rand(src.flames/2,src.flames)
		if(burning && !H.on_fire)
			H << "[SMAG]FUCK![_S]"
			H.flammable += rand(src.flames/2,src.flames+5)
			H.on_fire = 1
	..()

/obj/decal/cleanable/scorched_turf
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "scorched_turf"
	alpha = 180
	layer = 2.001
	mouse_opacity = 0.0
	name = ""

/*MISC INTERACTIONS*/
/mob/living/carbon/throw_impact(atom/hit_atom)
	Weaken(4)
	stunned  += 3
	shake_animation(src)
	playsound(src.loc, "slam", 50, 0)

	var/organ = src.organs[ran_zone("chest")]
	if (istype(organ, /datum/organ/external))
		var/datum/organ/external/temp = organ
		temp.take_damage(rand(3,8), 0)
		src.updatehealth()
		if(ishuman(src))
			var/mob/living/carbon/human/H = src
			H.UpdateDamageIcon()

	if(iscarbon(hit_atom))
		hit_atom.visible_message("[SRED][src] flies into [hit_atom]![_S]")
		var/mob/living/carbon/M = hit_atom
		M.Weaken(rand(3,7))
		M.stunned  += rand(2,6)
	else if(isturf(hit_atom) && hit_atom.icon_state == "wall2")
		var/image/I = image('icons/obj/JB_objs.dmi',hit_atom,"BLUNT",layer = 2.02)
		I.name = "stain"
		I.pixel_x = rand(0,16)
		I.pixel_y = rand(0,16)
		hit_atom.overlays += I
	else if(istype(hit_atom, /obj/window) && hit_atom.density)
		var/obj/window/W = hit_atom
		W.takeDamage(rand(8,20))
		if(!W.density && prob(35))	step(src, get_dir(src,W))

	if(bruteloss >= 50 && istype(hit_atom,/turf) && hit_atom.density && prob(bruteloss/1.5))	hit_atom.add_blood(src)

atom/movable/proc/approach_animation(atom/A)
	if(ismob(src))
		var/mob/M = src
		if(M.client && (A in M.client.screen))	return
	if(!src || !x || !y || !A || !A.y || !A.x)	return
	if (pixel_x == 0 && pixel_y == 0)
		if(A && A.y && A.x)
			if(A.x < x)	pixel_x -= 1
			else		pixel_x += 1
			if(A.y > y) pixel_y += 1
			else		pixel_y -= 1
		spawn(1)
			if(A && A.y && A.x)
				if(A.y > y) pixel_y += 1
				else		pixel_y -= 1
				if(A.x < x)	pixel_x -= 1
				else		pixel_x += 1
			spawn(1)	set_pix_x_y(0, 0)

/mob/living/proc/DEHUMANIZE_YOURSELF()
	var/spam = "<span style=\"background-color:black;color:white;\">DEHUMANIZE YOURSELF AND FACE TO BLOODSHED.<BR></span>"
	var/obj/overlay/dehumanize/O  = new/obj/overlay/dehumanize(src.client.screen)
	var/obj/overlay/dehumanize/O2 = new/obj/overlay/dehumanize(src.client.screen)
	O2.maptext_x = 246
	src.client.screen += O
	src.client.screen += O2
	var/C = 100
	while(C--)
		if(C > 52)	O.maptext  += spam
		else		O2.maptext += spam
//		src << spam
		src.paralysis = 20
		src.sleeping = 2
		sleep(2)
	sleep(200)
	src.paralysis = 0
	src << "[SMAG]<I>What was that about...?</I>[_S]"
	del(O)
	del(O2)

/mob/living/carbon/human/proc/Call_Kuromaru()
	for(var/obj/machinery/kuromaru/K in world)
		src << "[SRED]Kuromaru is currently busy. You can't imagine what with.[_S]"
		return

	src << "<I>Calling Kuromaru...</I>"
	if(!do_after(src, 60))	return
	new/obj/machinery/kuromaru(src.loc, src)

obj/machinery/kuromaru
	name = "Kuromaru"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "kuromaru"
	desc = "What in the world?"
	density = 1
	opacity = 1
	anchored = 1
	var/mob/living/carbon/human/summoning_culprit = null
	var/point_exchange = 250

	New(loc,  mob/living/carbon/human/H)
		if(istype(H))
			src.summoning_culprit = H
			summoning_culprit << "[SRED]You summon [src].[_S]"
		playsound(src.loc, 'sound/jbsounds/kuromarusummon.ogg', 55)
		var/IC = icon_state
		icon_state = null
		flick("kuromaru_summon",src)
		sleep(14)
		icon_state = IC
		..()
	Del()
		if(summoning_culprit)
			playsound(src.loc, 'sound/jbsounds/kuromarudismiss.ogg', 45)
			summoning_culprit << "[SRED]You dismiss [src].[_S]"
			summoning_culprit << browse(null, "window=kuromaru")
			summoning_culprit = null
		icon_state = null
		flick("kuromaru_dismiss",src)
		sleep(9)
		..()


obj/machinery/kuromaru/process()
	if(!summoning_culprit || (summoning_culprit && get_dist(src,summoning_culprit) > 2))	del(src)

obj/machinery/kuromaru/attackby(obj/item/I as obj, mob/user as mob)
	if(ishuman(user) && summoning_culprit == user)
		var/mob/living/carbon/human/H = user
		if(istype(I,/obj/item/weapon/sheet/yen))
			var/obj/item/weapon/sheet/yen/Y = I
			if(Y.amount < point_exchange)
				H << "[SRED]<H1>YOUR OFFERING IS PATHETIC.</H1>[_S]"
				viewers(src) << sound('sound/jbsounds/kuromaru_angry.ogg', volume=40)
				for(var/i=0,i<5,i++) spawn(i*3) if(src) flick("kuromaru_angry",src)
				return
			var/amt_of_points = floor(Y.amount / point_exchange)
			Y.amount -= amt_of_points * point_exchange
			H.culprit_points += amt_of_points
			H << "<BR><B>[SRED]You turn your Yen into [amt_of_points] points.[_S] You now have [H.culprit_points].</B>"

			viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
			for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)

			if(Y.amount <= 0)
				H.drop_from_slot(I)
				del(Y)
			src.show_hud(H)
			return
		else if(istype(I,/obj/item/weapon/underwear))
			if(findtext(I.name,H.real_name))
				H << "[SRED]<H1>KEEP YOUR FILTH TO YOURSELF, [pick("SCUM","WORM","VERMIN","WEAKLING")].</H1>[_S]"
				viewers(src) << sound('sound/jbsounds/kuromaru_angry.ogg', volume=40)
				for(var/i=0,i<5,i++) spawn(i*3) if(src) flick("kuromaru_angry",src)
				return

			viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
			for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)

			var/amt_of_points = (!istype(I,/obj/item/weapon/underwear/pantsu) ? 1 : 4)
			H.culprit_points += amt_of_points
			H << "<BR><B>[SRED]You turn [chaticon(I)] into [amt_of_points] points.[_S] You now have [H.culprit_points].</B>"
			H.drop_from_slot(I)
			del(I)
			src.show_hud(H)
			return
		else if(istype(I,/obj/item/weapon/organ/head))
			viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
			for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)
			H.culprit_points += 6
			H << "<BR><B>[SRED]You turn [chaticon(I)] into 6 points.[_S] You now have [H.culprit_points].</B>"
			H.drop_from_slot(I)
			del(I)
			src.show_hud(H)
			return
	..()

obj/machinery/kuromaru/attack_hand(mob/user as mob)
	if(ishuman(user) && user == summoning_culprit)
		if(user.a_intent == "hurt" && icon_state)
			del(src)
			return
		src.show_hud(user)
	else
		user << "[SRED]<H1>GO AWAY.</H1>[_S]"
		user.stunned += 5
		viewers(src) << sound('sound/jbsounds/kuromaru_angry.ogg', volume=40)
		for(var/i=0,i<5,i++) spawn(i*3) if(src) flick("kuromaru_angry",src)
	return

obj/machinery/kuromaru/proc/show_hud(mob/living/carbon/human/user as mob)
	if(!ishuman(user) || user != summoning_culprit || get_dist(user, src) > 1) return
	user << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}a{color:maroon;}a:hover{color:red;}\
	body{font-size:14px;background-color:black;color:silver;font-family:'Courier New',monospace;background:url(\'gif.gif\')}\
	</STYLE></HEAD><BODY><CENTER>"
	dat += "<DIV>YOU HAVE </div>[user.culprit_points]<DIV> POINTS TO SPARE.<BR>MAKE GOOD USE OF THEM.</DIV>"
	dat += "<HR>"
	dat += "<I>Kuromaru is selling Points for [src.point_exchange]<S>Y</S> each.</I><BR>"
	dat += "<A href='byond://?src=\ref[src];item_cosplay=1'>COSPLAY KIT</A> (36)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_announcement=1'>ANNOUNCEMENT</A> (14)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_katana=1'>KATANA</A> (12)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_chainsaw=1'>CHAINSAW</A> (10)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_kunai=1'>KUNAI</A> (9)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_x=1'>AXE</A> (8)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_toxins=1'>TETRODOTOXIN FLASK</A> (5)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_chloral=1'>CHLORAL HYDRATE FLASK</A> (5)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_jerrycan=1'>JERRYCAN</A> (8)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_disguise=1'>FULL DISGUISE</A> (6)<BR>"
//	dat += "<A href='byond://?src=\ref[src];item_sleepypen=1'>KNOCK-OUT PEN</A> (6)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_handcuffs=1'>HANDCUFFS</A> (6)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_incikey=1'>INCINERATOR KEY</A> (16)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_pendulum=1'>HYPNOTIC PENDULUM</A> (12)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_thermals=1'>THERMOGRAPHIC-SCOUTER</A> (4)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_cloak=1'>GETAWAY SMOKE BOMB</A> (4)<BR>"
	dat += "<A href='byond://?src=\ref[src];item_pick=1'>LOCKPICK</A> (3)<BR>"
	dat += "<HR>"
	dat += "</CENTER></BODY></HTML>"
	user << browse(dat, "window=kuromaru")
	onclose(user, "kuromaru")

/obj/machinery/kuromaru/Topic(href, href_list)
	..()
	if (!src || usr.stat || usr.restrained() || get_dist(src,usr) > 1 || !ishuman(usr) || src.summoning_culprit != usr)	return
	var/mob/living/carbon/human/H = usr
	if (usr.contents.Find(src) || (in_range(src, usr) && istype(src.loc, /turf)))
		if		(href_list["item_sleepypen"])	buy(H, "/obj/item/weapon/pen/sleepypen", 8)
		else if (href_list["item_cloak"])		buy(H, "/obj/item/weapon/smokebomb", 4)
		else if (href_list["item_pick"])		buy(H, "/obj/item/weapon/lockpick", 3)
		else if (href_list["item_thermals"])	buy(H, "/obj/item/clothing/glasses/thermal", 4)
		else if (href_list["item_incikey"])		buy(H, "/obj/item/weapon/incineratorkey", 16)
		else if (href_list["item_toxins"])		buy(H, "/obj/item/weapon/rc/glass/bottle/toxin", 5)
		else if (href_list["item_chloral"])		buy(H, "/obj/item/weapon/rc/glass/bottle/chloral", 5)
		else if (href_list["item_jerrycan"])	buy(H, "/obj/item/weapon/rc/ketchup/jerrycan", 8)
		else if (href_list["item_x"])			buy(H, "/obj/item/weapon/twohanded/axe", 8)
		else if (href_list["item_kunai"])		buy(H, "/obj/item/weapon/gun/black_key/kunai", 9)
		else if (href_list["item_chainsaw"])	buy(H, "/obj/item/weapon/twohanded/chainsaw", 10)
		else if (href_list["item_katana"])		buy(H, "/obj/item/weapon/twohanded/katana", 12)
		else if (href_list["item_disguise"])	buy(H, "/obj/item/weapon/storage/briefcase/disguise", 6)
		else if (href_list["item_handcuffs"])	buy(H, "/obj/item/weapon/handcuffs", 6)
		else if (href_list["item_pendulum"])	buy(H, "/obj/item/weapon/pendulum", 12)
		else if (href_list["item_cosplay"])
			if(H.culprit_points < 36)
				viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
				for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)
				H << "<H1>COME BACK WHEN YOU'RE A LITTLE RICHER.</H1>"
				return
			for (var/obj/item/thing in list(H.uwear, H.wear_suit, H.neck, H.w_uniform, H.trousers, H.l_shoe, H.r_shoe, H.l_sock, H.r_sock))
				H.drop_from_slot(thing)

			for (var/mob/M in viewers(H))	if(M.flash)	flick("e_flash", M.flash)

			if(H.gender == FEMALE)
				H.equip_if_possible(new /obj/item/clothing/head/cosplay(H), slot_head)
				H.stat_alt("HEC", 20)
			else
				H.stat_alt("POW", 20)

			playsound(H.loc, 'sound/jbsounds/vampire_holygarb.ogg', 75)
			new/obj/overlay/poof(get_turf(H))
			H.equip_if_possible(new /obj/item/clothing/suit/cosplay(H), slot_wear_suit)
			H.equip_if_possible(new /obj/item/clothing/shoes/cosplay(H), slot_l_shoe)
			H.equip_if_possible(new /obj/item/clothing/shoes/cosplay(H), slot_r_shoe)
			H.culprit_points -= 36
			H.visible_message("[SCYA]<I>[chaticon(H)] undergoes an incredible transformation!!</I>[_S]",\
"[SBLU]<I>You muster up all your Genki to take in the true beauty of Cosplay and embody the full capabilities of your character!</I>[_S]<BR>\
[SRED]<I>Your <B>[H.gender == MALE ? "POWER" : "HAND-EYE COORDINATION"]</B> is increased by <B>20</B>!</I>[_S]")
			src.show_hud(H)
		else if (href_list["item_announcement"])
			if(H.culprit_points < 14)
				viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
				for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)
				H << "<H1>COME BACK WHEN YOU'RE A LITTLE RICHER.</H1>"
				return

			var/A = input(H, "What do you want to announce?", "School Announcement", null) as message
			A = copytext(trim(say_emphasis(A)),1,800)

			if(A)
				if(length(A) < 24)
					H << "[SMAG]I think I can make a better announcement than that.[_S]"
					return

				for(var/mob/M in world)
					if(istype(M,/mob/new_player) || !M.client)	continue
					M << sound('sound/jbsounds/announcement.ogg', volume=75)
					M << "<HR><CENTER><B><U><FONT SIZE=4 COLOR=RED>School Announcement</FONT></U></B><BR><I>[A]</I></CENTER><HR>"
				H.culprit_points -= 14
			src.show_hud(H)
	return

obj/machinery/kuromaru/proc/buy(mob/living/carbon/human/user as mob, textpath, cost)
	if(!user)	return
	if(!ishuman(user) || user != summoning_culprit || get_dist(user, src) > 1 || !isnum(cost)) return

	if(user.culprit_points >= cost)
		var/itm = text2path(textpath)
		if(ispath(itm))
			var/obj/item/I = new itm
			I.loc = get_turf(user)
			user.culprit_points -= cost
	else
		viewers(src) << sound('sound/jbsounds/kuromaru_happy.ogg', volume=40)
		for(var/i=0,i<4,i++) spawn(i*3) if(src) flick("kuromaru_happy",src)
		user << "<H1>COME BACK WHEN YOU'RE A LITTLE RICHER.</H1>"

	src.show_hud(user)

/obj/item/weapon/pendulum
	name = "pendulum"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pendulum"
	item_state = "pendulum"
	desc = "Try not to look too hard at it; Get someone else instead."
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')

	force = 0.0
	throwforce = 0.0

/obj/item/weapon/pendulum/attack(mob/target as mob, mob/user as mob, def_zone, params)
	if(target && user && target != user && ishuman(target) && !user.stat && icon_state == "pendulum")
		var/mob/living/carbon/human/H = target
		if(H.mind && !H.mind.special_role && !H.mind.accomplice_to)
			target.visible_message("[chaticon(user)] brandishes a [chaticon(src)] at [chaticon(target)]!",\
			"<CENTER><FONT SIZE=5 COLOR=#FF00FF>OBEY.</FONT></CENTER>")
			if(!do_mob(user, target, 50))	return
			src.icon_state = "pendulum0"
			src.desc = "A cheap gag used by disillusioned con artists to fool the illusioned."

			H.mind.accomplice_to = user.real_name
			flick("e_flash",H.flash)
			H << sound('sound/jbsounds/roundstart_accomplice.ogg', volume=85)
			user << sound('sound/jbsounds/roundstart_accomplice.ogg', volume=85)

			H << "[SRED][chaticon(user,rn=1)] has lured you into a trance. In this state, you have no choice but \
to help them by all means necessary and follow all of their orders, after all, what else can you do?[_S]<BR>"
			user << "[SRED][chaticon(H,rn=1)] is now completely bound to all your orders. This trance will last until the sunrise, giving you \
enough time to take complete control over this newfound state of hypnosis and make someone do your dirty work.[_S]"
		else	user << "[SMAG]<I>This one is useless to me.</I>[_S]"
		return
	..()


/obj/item/weapon/gun/black_key/kunai
	name = "pocket kunai"
	icon = 'icons/obj/items.dmi'
	icon_state = "kunai9"
	item_state = "nails"
	desc = "Ninja darts. Watch out for your classmates' eyes!"
	attack_type = "BLADE"
	hitsound = list('sound/jbsounds/atk_shard1.ogg','sound/jbsounds/atk_shard2.ogg','sound/jbsounds/atk_shard3.ogg')
	force = 6.0
	w_class = 1.0
	count = 9
	HEC_req = 10

/obj/item/weapon/gun/black_key/kunai/fire_at(atom/target, mob/user)
	src.count--
	src.icon_state = "kunai[count]"
	user.visible_message("[chaticon(user)] throws a <B>Kunai</B> at [chaticon(target)]![_S]")
	user.friendly_approach(target)
	playsound(user, 'sound/jbsounds/vampire_black_key.ogg', 65, 1)
	create_beam(user, target, /obj/beam/a_laser/kunai)

	if (src.count <= 0)
		user.drop_from_slot(src)
		del(src)
		return
	return

/obj/beam/a_laser/kunai
	name = "Kunai"
	icon_state = "kunai"
	Bump(atom/A as mob|obj|turf|area)
		spawn(0)
			if(A && ishuman(A))
				var/mob/living/carbon/human/H = A
				var/dam_zone = pick("l_leg", "r_leg", "l_leg", "r_leg", "groin")
				if (H.organs[dam_zone])
					var/datum/organ/external/affecting = H.organs[dam_zone]
					affecting.take_damage(rand(14,16), 1)
					H.UpdateDamageIcon()
					H.updatehealth()
			playsound(src.loc, pick('sound/jbsounds/atk_shard1.ogg','sound/jbsounds/atk_shard2.ogg','sound/jbsounds/atk_shard3.ogg'), 70)
			del(src)



obj/machinery/sauna
	name = "sauna control"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "sauna"
	density = 1
	anchored = 1
	var/temp = T20C
	var/desired_temp = T20C
	var/turf/steam

	New()
		..()
		if(istype(src.loc.loc,/area/school/sauna))
			var/area/school/sauna/S = src.loc.loc
			S.controller = src

	process()
		if(desired_temp > temp)			temp += (rand(5,95)/100) + ((desired_temp - temp) / rand(60,100))
		else if(desired_temp < temp)	temp -= rand(0,1)

		if(steam && prob(30) && (temp-T0C > 45))
			var/list/L = list(steam)
			for(var/turf/T in orange(1,steam))	L += T
			var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
			S.set_up(5,0,pick(L),null)
			S.start()

	attack_hand(mob/user as mob)
		user.friendly_approach(src)
		if(ishuman(user))
			playsound(src.loc, 'sound/jbsounds/vend_button.ogg', 55)
			var/mob/living/carbon/human/H = user
			var/INP = input(H, "Please input the target temperature.", "Target Temperature", null) as null|num
			if(INP && isnum(INP))
				if(!H.client || H.stat || H.lying || get_dist(H,src) > 1)	return
				INP = max(T20C,min(T0C+200,trunc(INP)+T0C))
				if(src.desired_temp > INP)
					H.visible_message("[SBLU][chaticon(usr)] lowers the target temperature on <B>[src]</B>.[_S]")
				else if(src.desired_temp < INP)
					H.visible_message("[SRED][chaticon(usr)] raises the target temperature on <B>[src]</B>.[_S]")
				else	H.visible_message("[chaticon(usr)] adjusts the target temperature on <B>[src]</B>.")
				src.desired_temp = INP
				playsound(src.loc, 'sound/jbsounds/vend_button.ogg', 55)
		return

	examine()
		set src in view()
		..()
		usr << "Target Temperature: <B><I>[trunc(desired_temp-T0C)]°C</I></B>. Current Temperature: <B><I>[trunc(temp-T0C)]°C</I></B>."
		return

obj/decal/fun_image
	name = ""
	mouse_opacity = 0
	layer = 999
	screen_loc = "1,1"

/client/proc/show_image_to_all()
	set category = "Admin"
	set name = "Show Fun Image"

	var/icon/I = input("Pick an icon:","Pick an image") as null|icon
	var/sound/soundd = input("Pick a sound:","Pick a sound") as null|sound
	var/durati = input("Seconds? (Max: 15)","Duration") as num
	if(durati > 15)	durati = 15
	var/list/clientz = list("Everyone")
	for (var/client/C)
		clientz += C
	var/client/playrs = input("Pick a player","Victim") in clientz
	if (I)
		var/obj/decal/fun_image/S = new/obj/decal/fun_image()
		S.icon = I

		if(playrs == "Everyone")
			for (var/client/C)
				C.screen += S
				if(soundd) C << sound(soundd,repeat=0,wait=0,volume=80,channel=C_ADMIN)
				spawn(durati*10)	C.screen -= S
				spawn(durati*10) C << sound(null,repeat=0,wait=0,volume=80,channel=C_ADMIN)
		else
			playrs.screen += S
			if(soundd) playrs << sound(soundd,repeat=0,wait=0,volume=80,channel=C_ADMIN)
			spawn(durati*10) playrs.screen -= S
			spawn(durati*10) playrs << sound(null,repeat=0,wait=0,volume=80,channel=C_ADMIN)
		sleep(durati*10)
		del(S)

/obj/meatchute
	name = "meat chute"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "meatchute"
	desc = "Who's going down, who's going down?"
	density = 1
	anchored = 1.0

/obj/meatchute/attackby(obj/item/weapon/grab/G as obj, mob/user as mob)
	if (!isgrab(G) || dir == NORTH)	return
	if (!isgrab(G) || !ishuman(G.affecting))
		user << "[SRED]This item is not suitable for [src]![_S]"
		return
	var/mob/living/carbon/human/H = G.affecting
	user.visible_message("[SCYA][user] is trying to stuff [H] into [src]![_S]")
	if(!do_after(user, 200))	return
	if(!G)	return
	playsound(user.loc, 'sound/jbsounds/chutedrop.ogg', 60, 0)
	H.visible_message("[SCYA][user] drops [H] down [src]![_S]","[SRED]<B><I>You fall down [src] and into the kitchen!</I></B>[_S]")
	H.loc = locate(x,y,z-1)
	H.stunned += 50
	H.Weaken(50)
	H.paralysis += 50
	H.lying = 1
	playsound(H.loc, "slam", 60, 0)
	if(H.organs["head"])
		var/datum/organ/external/lf = H.organs["head"]
		lf.take_damage(rand(40,65), rand(0,15))
		H.UpdateDamageIcon()
		H.updatehealth()
	if(H.organs["chest"])
		var/datum/organ/external/rf = H.organs["chest"]
		rf.take_damage(rand(40,65), rand(0,15))
		H.UpdateDamageIcon()
		H.updatehealth()
	del(G)
	return

/obj/stool/ceilingfan
	name = "ceiling fan"
	desc = "You think you know what you could do with this, but you're not a fan of the idea."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "fan0"
	anchored = 1.0
	alpha = 125
	pixel_y = 30
	layer = 5.5
	filters = filter(type="drop_shadow", size=1, x=0, y=-30, color="#0000004D")
	var/obj/item/noose = null
	var/on = 0.0

/obj/stool/ceilingfan/proc/update_icon()
	src.overlays.Cut()
	if(src.noose)
		var/image/I = image(icon, icon_state="noose[src.buckled ? "1" : "0"]")
		I.pixel_y = -12
		src.overlays += I

/obj/stool/ceilingfan/proc/process()
	for(var/i=1, i<=12, i++)
		spawn(i)
			if(src.icon_state == "fan0")	break
			if(src)
				if(i % 3 == 0)
					src.dir = turn(src.dir, -90)
					if(src.buckled)	src.buckled.change_dir(src.dir)
			if(i == 12)				src.process()

/obj/stool/ceilingfan/Del()
	if (ismob(src.buckled))	src.attack_hand(src.buckled)
	..()
	return

/obj/stool/ceilingfan/MouseDrop_T(mob/M as mob, mob/user as mob)
	if (!src.noose || !ismob(M) || get_dist(src, M) > 0 || user.restrained() || user.lying || user.stat || src.buckled)	return

	if (M == usr)
		var/pick = pick("Is that what you want?","Your waifu beckons from within the noose.\nWill you join her?",\
"Failure usually results in permanent paralysis.\nAre you sure?","This will ruin everyone's day.\nWhat will people say?","Don't forget to \
leave a note.\nAre you really ready to go?")
		if(alert(M,pick,"Ceiling Fan","Yes","Nevermind") == "Yes")
			user.visible_message("[SRED]<I>[chaticon(M)] pulls [himself(M)] up to <B>the noose</B> on [chaticon(src)]...</I>[_S]")
			if(do_after(M,100))
				if(!src.noose || get_dist(src, M) > 0 || user.lying || user.stat || src.buckled)	return
				user.visible_message("[SRED]<I>[chaticon(M)] fits [his(M)] head into <B>the noose</B>.</I>[_S]")
			else
				user.visible_message("[SBLU]<I>[chaticon(M)] gives up.</I>[_S]")
				return
		else	return
	else if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.visible_message("[SRED]<I>[chaticon(H)] tries lifting [chaticon(M)] up to <B>the noose</B>.</I>[_S]")
		if(!do_mob(H,M,150))	return
		if(!src.noose || get_dist(src, M) > 0 || user.lying || user.stat || src.buckled)	return
		if(prob(H.get_stat("POW")**1.6))
			H.visible_message("[SRED]<I>[chaticon(H)] lifts [chaticon(M)] up to <B>the noose</B>.</I>[_S]")
		else
			H.Weaken(5)
			M.Weaken(5)
			H.visible_message("[SBLU]<I>[chaticon(M)] falls on [chaticon(H)]!</I>[_S]")
			playsound(H.loc, 'sound/jbsounds/drop_clothes.ogg', 20)
			return
	else return

	playsound(M.loc, 'sound/jbsounds/necksnap.ogg', 80)
	M.visible_message("[SRED]<B><I>[chaticon(M)] begins gagging horribly!</I></B>[_S]")
	M.oxyloss += 35
	M.pixel_y = 3.0
	M.anchored = 1
	M.buckled = src
	M.loc = src.loc
	src.buckled = M
	src.update_icon()
	return

/obj/stool/ceilingfan/attack_hand(mob/user as mob)
	if (src.buckled)
		if(user == src.buckled)	return
		user.visible_message("[SRED]<B><I>[chaticon(src.buckled)] falls from [chaticon(src)]!</I></B>[_S]")
		src.buckled.pixel_y = 0.0
		src.buckled.anchored = 0
		src.buckled.Weaken(5)
		src.buckled.buckled = null
		src.buckled = null
		playsound(src.loc, 'sound/jbsounds/drop_clothes.ogg', 20)
	else if(noose)
		user.visible_message("[chaticon(user)] removes [chaticon(noose)] from [chaticon(src)].")
		if(noose.dropsound.len)	playsound(src.loc, pick(noose.dropsound), 60)
		src.noose.loc = src.loc
		src.noose = null
	src.update_icon()
	return

/obj/stool/ceilingfan/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(istype(W,/obj/item/weapon/brownbelt) && !src.noose)
		user.visible_message("[chaticon(user)] ties [chaticon(W)] up to [chaticon(src)] as a noose.")
		user.drop_from_slot(W)
		W.loc = src
		src.noose = W
		if(W.dropsound.len)	playsound(src.loc, pick(W.dropsound), 60)
		src.update_icon()
		return
	..()


/obj/stool/ceilingfan/MouseDrop(atom/over_object)
	if (ishuman(over_object) && over_object == usr)
		var/mob/living/carbon/human/H = over_object

		H.visible_message("[SBLU][chaticon(H)] pulls the chain on [chaticon(src)].[_S]","[SBLU]You pull the chain on [chaticon(src)][_S].")

		if(icon_state == "fan0")
			src.icon_state = "fan1"
			src.process()
		else
			src.icon_state = "fan0"
	src.update_icon()

	..()

/mob/living/verb/Jankenpon(mob/target as mob in oview(1))
	set name = "Jankenpon"

	if(!src.client || src.stat || src.paralysis || src.sleeping || src.stunned || src.weakened)	return

	if(!target.client || target.stat || target.paralysis || target.sleeping || target.stunned || target.weakened || isnoise(target))
		usr << "[SRED][chaticon(target)] doesn't seem interested in Jankenpon.[_S]"
		return

	var/your_choice = input(usr,"Carefully choose your attack.","Jankenpon","Picking") in list("Rock","Paper","Scissors","None")
	if(your_choice == "None" || get_dist(usr,target) > 1)	return

	target.visible_message("[SRED]<B>[chaticon(usr)] wants to challenge [chaticon(target)]!</B>[_S]",\
	"[SRED]<B>[usr] is going to challenge you to Jankenpon! Get ready!</B>[_S]")
	if(!do_after(target,30))	return	// don't get caught off guard

	var/opponent_choice = input(target,"Carefully choose your attack.","Jankenpon","Picking") in list("Rock","Paper","Scissors","None")
	if(opponent_choice == "None" || get_dist(target,usr) > 1)
		target.visible_message("[SRED][chaticon(target)] cowers away from Jankenpon![_S]")
		return

	target.say("Jankenpon!!")
	target.approach_animation(usr)
	usr.say("Jankenpon!!")
	usr.approach_animation(target)
	usr.visible_message("\icon[target.headicon()] <B>[opponent_choice]</B> vs \icon[usr.headicon()] <B>[your_choice]</B>!")

	if(opponent_choice == your_choice)
		target.say("Aiko Desho!")
		usr.say("Aiko Desho!")
		return

	var/you_win = 0
	if(opponent_choice == "Rock" && your_choice == "Paper")				you_win = 1
	else if(opponent_choice == "Paper" && your_choice == "Scissors")	you_win = 1
	else if(opponent_choice == "Scissors" && your_choice == "Rock")		you_win = 1

	if(you_win) usr.visible_message("[SGRN][chaticon(usr)] wins![_S]")
	else		target.visible_message("[SGRN][chaticon(target)] wins![_S]")
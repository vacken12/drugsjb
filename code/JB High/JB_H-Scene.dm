/mob/var/h_scene_meter = 0

/mob/proc/show_h_scene_menu()
	return

/mob/proc/is_covered(part)
	if(ishuman(src))
		var/mob/living/carbon/human/H = src

		switch(part)
			if("mouth")
				return (istype(H.wear_mask,/obj/item/clothing/mask/noh) || istype(H.wear_mask,/obj/item/weapon/underwear) \
				|| istype(H.wear_mask,/obj/item/weapon/underwear) || istype(H.wear_mask,/obj/item/weapon/handcuffs/tape))
			if("groin")
				if(H.uwear)	return 1
				return (H.trousers && !istype(H.trousers,/obj/item/clothing/bottom/skirt))
			if("chest")
				if(H.w_uniform)	return 1
				if(H.wear_suit)	return (!(H.wear_suit.icon_state in list("summertopU", "blazerU", "gakuranU")))

			////////////////////////

			if("l_arm", "r_arm")
				if(istype(H.wear_suit, /obj/item/clothing/suit/church) || istype(H.wear_suit, /obj/item/clothing/suit/blazer) || \
				istype(H.wear_suit, /obj/item/clothing/suit/fuku/long) || istype(H.wear_suit, /obj/item/clothing/suit/robe) || \
				istype(H.wear_suit, /obj/item/clothing/suit/sblazer) || istype(H.wear_suit, /obj/item/clothing/suit/sgakuran))	return 1
				return (istype(H.w_uniform, /obj/item/clothing/under/blackturtleneck) || \
				istype(H.w_uniform, /obj/item/clothing/under/church) || istype(H.w_uniform, /obj/item/clothing/under/whiteshirt))

			if("l_leg", "r_leg")
				if(istype(H.wear_suit, /obj/item/clothing/suit/robe))	return 1
				if(H.trousers)
					return (!istype(H.trousers, /obj/item/clothing/bottom/gymshorts) && !istype(H.trousers, /obj/item/clothing/bottom/skirt) \
					&& !istype(H.trousers, /obj/item/clothing/bottom/vampire) && !istype(H.trousers, /obj/item/clothing/bottom/swimbriefs) )

			if("face")		return (H.hiding_identity())
			if("l_hand")	return (H.l_glove)
			if("r_hand")	return (H.r_glove)
			if("l_foot")	return (H.l_sock || H.l_shoe)
			if("r_foot")	return (H.r_sock || H.r_shoe)

	return 0

/mob/living/carbon/human/show_h_scene_menu(mob/user as mob)
	if(user.gender != src.gender && ticker.round_special == "Tragic Yuri")
		user << "[SMAG]<I>[user.gender == FEMALE ? "Boys" : "Girls"] have always been dull creatures...</I>[_S]"
		return

	user << browse_rsc('icons/COOL2.gif', "gif2.gif")
	user.machine = src
	var/dat = "<HTML><HEAD><meta charset=\"utf-8\" /><STYLE>a{font-size: 16px;font-weight: 500;color:red;}\
	body{font-size:18px;color:#00BFFF;font-family:'Courier New',monospace;background:url(\'gif2.gif\');background-color:#FFB6C1;}\
	</STYLE></HEAD><BODY><CENTER>"
	dat+="<DIV><B>[src.name]</B></DIV>"
	dat+="<BR><a href='?src=\ref[src];h=mouth'>Mouth</a>"
	if(src.gender == FEMALE)
		dat+="<BR><a href='?src=\ref[src];h=oppai'>Oppai</a>"
	if(has_appendage(src))	dat+="<BR><a href='?src=\ref[src];h=cock'>Cock</a>"
	else					dat+="<BR><a href='?src=\ref[src];h=vagina'>Vagina</a>"
	dat+="<BR><a href='?src=\ref[src];h=ass'>Ass</a>\
	</CENTER></BODY></HTML>"
	user << browse(dat, "window=H[src.name];size=200x250")
	onclose(user, "H[src.name]")
	return

mob/proc/friendly_approach(mob/M)
	if(!src || !x || !y || !M || !M.y || !M.x)	return
	if (pixel_x == 0 && pixel_y == 0 && M && M.y && M.x)
		if(M.x == x && M.y == y)
			pixel_x+=rand(0,1)
			pixel_y+=rand(0,1)
		if		(M.x < x)	pixel_x -= 1
		else if	(M.x > x)	pixel_x += 1

		if		(M.y > y)	pixel_y += 1
		else if	(M.y < y)	pixel_y -= 1
		spawn(2)	set_pix_x_y(0, 0)

/*DENPA METER*/
/mob/living/carbon/proc/denpa_up(var/amt, var/limit)
	if(hall_cha < limit)	hall_cha = min(hall_cha+amt,limit)

/mob/proc/denpa_sound()
	var/Pick = pick("talk","walk","run", "emote")

	var/sfile = 'sound/jbsounds/talk.ogg'
	if(Pick == "walk" || Pick == "run")
		sfile = pick('sound/jbsounds/footstep1.ogg', 'sound/jbsounds/footstep2.ogg',\
	'sound/jbsounds/footstep3.ogg','sound/jbsounds/footstep4.ogg')

	switch(Pick)
		if("talk")
			src << sound(sfile, volume=20)
		if("walk")
			var/x = rand(1,7)
			for(var/i=0, i<x, i++)	spawn(i*rand(10,24))	src << sound(sfile, volume=25)
		if("run")
			var/x = rand(2,5)
			for(var/i=0, i<x, i++)	spawn(i*rand(6,14) )	src << sound(sfile, volume=80)
		if("emote")
			sfile = pick('sound/jbsounds/V/f_giggle1.ogg','sound/jbsounds/V/f_giggle2.ogg','sound/jbsounds/V/f_giggle3.ogg', \
'sound/jbsounds/V/f_giggle4.ogg', 'sound/jbsounds/V/f_laugh1.ogg', 'sound/jbsounds/V/f_laugh2.ogg', \
'sound/jbsounds/V/f_scream1.ogg','sound/jbsounds/V/f_scream2.ogg','sound/jbsounds/V/f_scream3.ogg','sound/jbsounds/V/f_scream4.ogg',\
'sound/jbsounds/V/m_scream1.ogg','sound/jbsounds/V/m_scream2.ogg')
			src << sound(sfile, volume=80/rand(3,7))


/mob/proc/denpa_door()
	for(var/obj/machinery/door/D in view(2,src))
		if(D.density && D.opacity)
			var/msg = pick(dd_file2list("config/studentquotes.txt"))
			src.show_message("<I><B>\icon[D] From behind [D]...</B> \"[stars(replacetext(msg, "&#39;", null), rand(65,95))]\"</I>", 2)
			src << sound('sound/jbsounds/talk.ogg', volume=20/(rand(2,6)) )
			return 1
	if(!(src.mind && src.mind.special_role == "Sleeper") && prob(30))
		src << "<B>You hear a voice in your head... <I>[pick(dd_file2list("config/studentquotes.txt"))]</I></B>"
	return


/mob/proc/denpa_hallucinate()
	var/list/turfs = list()
	for(var/turf/T in view(7,src))
		if(!T.density && T.name == "floor" && !(get_dir(src.loc, T) in list(turn(dir,180),turn(dir,135),turn(dir,225))))	turfs |= T
	if(!turfs.len)	return
	var/turf/location = pick(turfs)

	if(isturf(location))
		if(src.mind && src.mind.special_role == "Sleeper")
			var/obj/overlay/sleeper/S = new/obj/overlay/sleeper(location)
			var/image/I = image('icons/mob/delirium.dmi',S,"[rand(1,18)]",15)
			var/r = rand(4,10)
			src << I
			for(var/i=0, i<=r, i++)
				spawn(i*4)
					if(S && src)
						S.loc = get_step_to(S, src)
						S.dir = get_dir(S, src)
						if(S.loc == src.loc)
							i = r
							if(prob(50))
								var/p = pick("Another connection has been made using your login key.  This session has been terminated.",\
								"Connection closed.","Lord JB watches you, [src.key].","Awaken, Sleeper.",\
								"Saved screenshot to <A HREF='#'>[src.lastKnownIP]</A>","Unable to open cache file.",\
								"Connection failed after handshake. (code 0: no/unknown reason)<BR>Reconnecting in 10 seconds...")
								src << "<pre class='system system'>[p]</pre>"
					if(i==r)
						if(src && src.client)	src.client.images.Remove(I)
						del(I)
						break
			return
		var/image/I = image("icon"='icons/obj/JB_objs.dmi', "icon_state"="unknown", "loc"=location, "dir"=pick(alldirs), "layer"=4.01)
		src << I
		I.alpha = 0
		spawn(1)	animate(I, alpha=255, time=5)
		spawn(rand(10,25))
			animate(I, alpha=0, time=5)
			spawn(5)	del(I)

/mob/proc/denpa_surprise()
	if (!src.client)	return

	var/obj/decal/fun_image/S = new/obj/decal/fun_image()
	S.layer = 18.5
	S.icon = file("icons/pc/D/[rand(1,41)].jpg")
	client.screen += S

	var/choose = pick("wave","bloom","zoom")
	var/limit = rand(10,21)

	if(choose == "bloom")	animate(S, color=rgb(rand(220,255),rand(220,255),rand(220,255)), time=limit)

	if(src.mind && src.mind.special_role == "Sleeper")	S.icon = file("icons/pc/D/D/[rand(1,21)].jpg")

	if(prob(6))
		var/x = rand(1,2)
		S.icon = file("icons/pc/D/denpa[x].gif")
		if(x == 2)	choose = null

	client << sound(file("sound/jbsounds/D/kuromaru[rand(0,14)].ogg"), volume=100, channel=C_DENPA)
	for(var/i=1, i<=limit, i++)
		spawn(i)
			if(S)
				switch(choose)
					if("wave") //static
						S.filters = filter(type="wave", x=rand(i*1,i*10), y=rand(i*1,i*3), size=rand(0,10), flags=WAVE_BOUNDED)
						S.color = prob(33+i) ? "#809080" : null
						S.alpha = rand(-20,330)
					if("bloom") //gradual bloom
						S.filters = filter(type="bloom", threshold="#000000", size=i*rand(0,6), offset=i*25)
						S.alpha = rand(-20,330)
					if("zoom")
						S.transform *= 1+(i/rand(900,1200))
						S.alpha = rand(0,455)
			if(i == limit)
				client.screen -= S
				del(S)
				break


/mob/living/carbon/human/proc/esper_magic(mob/living/carbon/human/target as mob in view(7,src))
	set name = "- Esper's Magic -"

	if(ishuman(target))
		if(target.disguised_as_kumakuro())
			usr << "[SMAG]I have no interest in this stupid bear.[_S]"
			return

		if((target.mutations & 64) ||  target.stat)
			usr << "[SMAG]I better leave that alone.[_S]"
			return

		var/mob/living/carbon/human/H = target
		var/X = (H.gender == FEMALE ? "Change Cup Size" : null)
		var/option = input(usr, "What would you like to do to [target]?", "Esper's Magic", null) as null|anything in list("Change Gender", \
		"Change Hair Color", "Change Hairstyle", "Change Eye Color", "Change Skin Tone", X, "Change Katana Size", "Read Mind", "Beam Thought")
		var/poof = 1

		if(!(H in view(usr)))	return

		switch(option)
			if("Change Gender")
				if(!(H in view(usr)))	return

				if(H.gender == MALE)
					H.gender = FEMALE
					H.b_size = pick("A","B","C","D","E")
					H.d_size = 0.0
				else
					H.gender = MALE
					H.d_size = rand(4,16)
					H.b_size = ""

				H.update_body()
				H.update_clothing()

			if("Change Hair Color")
				var/new_hair = input(usr, "What will [his(H)] new hair color be?", "Esper's Magic", H.h_color) as null|color
				if(new_hair && (H in view(usr)) )
					if(new_hair == H.h_color)	return
					H.h_color = new_hair
					H << "[SGRN]You feel a difference in your hair![_S]"
				else return

			if("Change Hairstyle")
				var/list/L = (target.gender == MALE ? (male_hairstyles) : (female_hairstyles))
				var/new_hair = input(usr, "What will [his(H)] new hairstyle be?", "Esper's Magic", H.h_style) as null|anything in L
				if(new_hair && (H in view(usr)) )
					if(new_hair == H.h_style)	return
					H.h_style = new_hair
					H << "[SGRN]You feel a difference in your hair![_S]"
				else return

			if("Change Eye Color")
				var/new_eyec = input(usr, "What will [his(H)] new eye color be?", "Esper's Magic", H.e_color) as null|color
				if(new_eyec && (H in view(usr)) )
					if(new_eyec == H.e_color)	return
					H.e_color = new_eyec
					H.update_body()
					H << "[SGRN]You feel a difference in your eyes![_S]"
				else return

			if("Change Skin Tone")
				var/new_tone = input(usr, "What will [his(H)] new skin tone be? (1-115)", "Esper's Magic", H.s_tone+35) as num
				if(isnum(new_tone) && (H in view(usr)) )
					H.s_tone = max(min(round(new_tone), 115), 1)
					H.s_tone = -H.s_tone + 35
					H.update_body()
					H << "[SGRN]You feel a difference in your skin![_S]"
				else return

			if("Change Cup Size")
				var/new_boob = input(usr, "What will [his(H)] new cup size be?", "Esper's Magic", H.b_size) as null|anything in list("A","B",\
				"C","D","E")
				if(new_boob && (H in view(usr)) )
					if(new_boob == H.b_size)	return
					H.b_size = new_boob
					H.update_body()
					H.update_clothing()
					H << "[SGRN]You feel a difference in your chest![_S]"
					H << 'sound/jbsounds/mood_shy.ogg'
				else return

			if("Change Katana Size")
				var/new_dick = input(usr, "[!H.d_size ? "[H] does not currently have a Katana.\n" : ""]How long should [his(H)] \
				Katana be? (0-50cm)", "Esper's Magic", H.d_size) as null|num
				if(isnum(new_dick) && (H in view(usr)) )
					if(new_dick == H.d_size)	return
					new_dick = max(0,min(50,new_dick))
					if(src.gender == MALE && new_dick == 0)	new_dick = 1
					H.d_size = new_dick
					H << "[SGRN]You feel a BIG difference in your underwear![_S]"
					H << 'sound/jbsounds/mood_shy.ogg'
				else return

			if("Read Mind")
				if(H.mind && usr.mind)
					H.mind.show_memory(usr)
					H << sound('sound/jbsounds/buttonhover.ogg', volume=50)
				else
					usr << "[SMAG][chaticon(H)]'s mind is far too shielded for my Magic![_S]"
					usr << sound('sound/jbsounds/buttondeny.ogg', volume=50)
					return
				poof = 0

			if("Beam Thought")
				var/I = input(usr, "What will I say to [him(H)]?", "Esper's Magic") as text
				var/message = trim(copytext(sanitize(I), 1, MAX_MESSAGE_LEN))

				if(message)
					usr << "[SMAG]<B>I tell [chaticon(H)],</B>[_S] \"[message]\""
					usr << sound('sound/jbsounds/noise.ogg', volume=20)
					H << "<B>You hear a voice in your head... <I>[message]</I></B>"
				poof = 0
			else return

		if(poof)
			new/obj/overlay/poof(target.loc)
			playsound(target.loc, 'sound/jbsounds/poof.ogg', 55)
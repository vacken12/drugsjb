var/computer_password = 80085
var/list/suspects = list()	//traitor.dm:142	--	if this list is empty (default), one culprit will be added to it
							//						The other 2 (innocent) suspects are determined in determine_computer_password()

/datum/controller/gameticker/proc/determine_computer_password()
	computer_password = rand(10000,99999)

	var/list/folders = list()
	for(var/obj/item/weapon/folder/F in world)	if(!istype(F.loc.loc,/area/school/principal))	folders.Add(F)

	for(var/i=1, i<=4, i++)	// 5th digit is at a folder next to PC
		if(folders.len)
			var/obj/item/weapon/folder/special_folder = pick(folders)
			special_folder.revealing_digit = i
			folders.Remove(special_folder)

	if(suspects.len == 3)	return

	var/list/possible_suspects = list()
	for(var/mob/living/carbon/human/H in world)	if(H.client && !checktraitor(H))	possible_suspects.Add(H.name)

	if(possible_suspects.len >= 3)
		var/suspect_one = pick(possible_suspects)
		possible_suspects.Remove(suspect_one)
		suspects.Add(suspect_one)

		var/suspect_two = pick(possible_suspects)
		possible_suspects.Remove(suspect_two)
		suspects.Add(suspect_two)

		if(suspects.len == 3)
			//randomize suspects order
			var/list/temp_list = list()
			var/s_one = pick(suspects)
			temp_list.Add(s_one)
			suspects.Remove(s_one)
			var/s_two = pick(suspects)
			temp_list.Add(s_two)
			suspects.Remove(s_two)
			var/s_three = pick(suspects)
			temp_list.Add(s_three)
			suspects.Cut()

			suspects = temp_list.Copy()
	else
		//too few players
		suspects.Cut()

/obj/item/weapon/folder
	name = "folder"
	desc = "A folder full of boring documents. Maybe a faculty member would find this useful."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "folder1"
	item_state = "paper"
	dropsound = list('sound/jbsounds/drop_clothes.ogg')
	hitsound = list('sound/jbsounds/atk_soft1.ogg','sound/jbsounds/atk_soft2.ogg','sound/jbsounds/atk_soft3.ogg','sound/jbsounds/atk_soft4.ogg')
	var/revealing_digit = 0.0 // if 0, doesn't reveal anything
	var/pages = 6

	w_class = 3
	throwforce = 0.0

/obj/item/weapon/folder/attack_self(mob/user as mob)
	playsound(user.loc, 'sound/jbsounds/folder1.ogg', 35)

	if(ishuman(user))
		var/list/topics = list("School Budgeting","Festival Planning","Registered Clubs","Troublesome Students","Class of 198X",\
	"Lord JB's Specifications","Anio-Sensei Report","Faculty Salary Distribution","Student Discipline Report","Standard Procedure",\
	"200X Curriculum","Cellar Maintenace Reports","Kazuo-Sensei Medical Record","Sick Leave Records","Club Activity Funding",\
	"PROJECT-731","an old newspaper","unknown names and monochrome portraits","a blank page","red scribbles")
		var/mob/living/carbon/human/H = usr
		var/duration = 600/H.get_stat("INT")
		switch(H.get_stat("INT"))
			if(-INFINITY to 9)
				H << "[SMAG]<B>This is boring.</B>[_S]"
				return
			if(10 to 14)		duration *= 0.9
			if(15)				duration *= 0.8
			if(17 to 18)		duration *= 0.7
			if(19 to INFINITY)	duration *= 0.5

		if(!do_after(user,duration))	return
		playsound(user.loc, 'sound/jbsounds/folder2.ogg', 35)

		if(pages)
			user << "<I>... [pick(topics)] ...</I>"
			if(prob(90))	pages--
		else
			if(icon_state == "folder1")	icon_state = "folder[revealing_digit ? "3" : "2"]"
			var/number = copytext(num2text(computer_password),revealing_digit,revealing_digit+1)
			if(revealing_digit)	user << "[SBLU]<B>Principal's Password:</B>[_S]"
			switch(revealing_digit)
				if(0)	user << "[SRED]This boring document is useless![_S]"
				if(1)	user << "[SBLU][number]____[_S]"
				if(2)	user << "[SBLU]_[number]___[_S]"
				if(3)	user << "[SBLU]__[number]__[_S]"
				if(4)	user << "[SBLU]___[number]_[_S]"
				if(5)	user << "[SBLU]____[number][_S]"

/obj/jbcomputer
	name = "Computer"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "computer"
	desc = "Houses all your real friends."
	var/principal_pc_status = 0.0	// 1 : principal's PC
									// 2 : no more password
	var/scary_counter = 1.0
	anchored = 1.0
	layer = 5
	filters = filter(type="drop_shadow", size=1, x=0)

/obj/jbcomputer/principal
	name = "Principal's Computer"
	desc = "Crack the code before some maniac cracks you."
	principal_pc_status = 1.0
	pixel_y = 8

/obj/jbcomputer/examine()
	if(..())
		if(!principal_pc_status && isghost(usr))
			usr << output(null, "SchoolPC.output1")
			usr << output(output, "SchoolPC.output1")
			winset(usr,"SchoolPC","size=800x600")
			winshow(usr,"SchoolPC",1)
		return 1

/obj/jbcomputer/attack_hand(mob/user as mob)
	if(ishuman(user) && src.icon_state == "computer1" && src.loc && istype(src.loc.loc, /area/school/teacher))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit,/obj/item/clothing/suit/teksuit))
			var/A = input(usr, "What do you want to announce?", "Faculty Announcement", null) as message
			A = copytext(A,1,800)

			if(A)
				if(!H || !src)	return

				if(length(A) < 50)
					H << "[SMAG]I think I can make a better announcement than that.[_S]"
					return

				if(icon_state != "computer1" || get_dist(src, H) > 1 || !istype(H.wear_suit, /obj/item/clothing/suit/teksuit) || \
					H.stat || H.blinded || H.stunned)	return

				for(var/mob/M in world)
					if(istype(M,/mob/new_player) || !M.client)	continue
					M << sound('sound/jbsounds/announcement.ogg', volume=75)
					M << "<HR><CENTER><B><U><FONT SIZE=4 COLOR=RED>Faculty Announcement</FONT></U></B><BR><I>[A]</I></CENTER><HR>"
			return

	switch(principal_pc_status)
		if(1)
			var/pw = input(user,"The principal's computer is locked behind a password.","Password",null) as null|num
			if(pw == computer_password)
				src.visible_message("[SGRN]\icon[src] <B>Welcome, Lord JB.</B>[_S]")
				playsound(src.loc, 'sound/jbsounds/pcturnon.ogg', 45)
				principal_pc_status = 2.0
				icon_state = "computer1"
				desc = "Pray JB-Kouchou doesn't catch you snooping."
				set_light(3, 4, LIGHT_COLOR_BLUE)
			else
				src.visible_message("[SRED]\icon[src] <B>Wrong password.</B>[_S]")
				playsound(src.loc, 'sound/jbsounds/pcwrong.ogg', 65)
			return
		if(2)
			user.machine = src
			winshow(user,"PrincipalPC",1)
			return

	if(z == 1 && prob(35) && icon_state == "computer")	user.denpa_surprise()

	switch(icon_state)
		if("computer")
			icon_state = "computer1"
			set_light(3, 4, LIGHT_COLOR_BLUE)
			playsound(src.loc, 'sound/jbsounds/pcturnon.ogg', 45)
		if("computer1")
			user.machine = src
			user << output(null, "SchoolPC.output1")
			user << output(output, "SchoolPC.output1")
			winset(user,"SchoolPC","size=800x600")
			winshow(user,"SchoolPC",1)

var/output = ""
var/output_n = 1

mob/verb/messageboard()
	set hidden = 1
	var/obj/jbcomputer/computer
	for(var/obj/jbcomputer/A in view(1,usr))
		if(!A.principal_pc_status)
			computer = A
			break
	if((!ishuman(usr) && !isnoise(usr)) || !computer)	return

	var/m = winget(usr, "SchoolPC.input", "text")
	var/n = winget(usr, "SchoolPC.name", "text")
	if(!n)	n = "Anonymous Prophet"
	var/cl = ""
	var/id = ""

	if(clock)
		var/secs = num2text(clock.seconds)
		if(clock.seconds < 10)	secs = "0[secs]"
		cl = "        [clock.hours]:[clock.minutes ? (clock.minutes+1)*10 : "00"]:[secs]"

	if(computer)
		var/T = text2num("[computer.x][computer.y][computer.z]") * computer.x
		id = "        <FONT COLOR=#[T]>ID: [num2hex(floor(computer.x/1.6))][T]</FONT>"

	if(m && usr && usr.client && computer)
		winset(usr, "SchoolPC.input", "text=\"\"")
		output += "<B><FONT COLOR=BLUE>[output_n]</FONT>        NAME : <FONT COLOR=GREEN>[n]</FONT>        200X/XX/XX[cl][id]</B><BR>\
		    [html_encode(m)]<BR><BR>"
		output_n++
		usr << output(null, "SchoolPC.output1")
		usr << output(output, "SchoolPC.output1")
		playsound(computer.loc, 'sound/jbsounds/pcnotification.ogg', 80)
		log_game("[usr.ckey] sent \"[m]\" over [src] (X.Y.Z: [src.x].[src.y].[src.z])")
		for(var/obj/jbcomputer/B in view(7,usr))
			if(B.icon_state == "computer1")	for(var/mob/M in range(1,B))	if(M.machine == B)	B.attack_hand(M)

/mob/verb/schoolpc(instruction as text)
	set hidden = 1

	var/obj/jbcomputer/computer = (istype(src.machine,/obj/jbcomputer)) ? src.machine : null

	if(computer)
		playsound(src.loc, 'sound/jbsounds/pcmouse.ogg', 50)
		switch(instruction)
			if("start_menu_toggle")
				var/visible = (winget(usr, "SchoolPC.startmenu", "is-visible") == "true") ? 1 : 0
				winset(src,"SchoolPC.startmenu","is-visible=[!visible ? "true" : "false"]")
				winset(src,"SchoolPC.turnoff","is-visible=[!visible ? "true" : "false"]")
			if("shutdown")
				winset(src,"SchoolPC.startmenu","is-visible=false")
				winset(src,"SchoolPC.turnoff","is-visible=false")
				playsound(computer.loc, 'sound/jbsounds/pcshutdown.ogg', 65)
				computer.icon_state = "computer"
				computer.set_light(0)
				for(var/mob/M in range(1,computer))
					if(M.machine == computer)
						M.machine = null
						winshow(M,"SchoolPC",0)
				computer = null

	winshow(usr,"SchoolPC",computer ? 1 : 0)

/mob/verb/computer(instruction as text)
	set hidden = 1

	var/obj/jbcomputer/computer
	for(var/obj/jbcomputer/A in view(1,src))
		if(A.principal_pc_status)
			computer = A
			break
	if(computer)
		playsound(src.loc, 'sound/jbsounds/pcmouse.ogg', 50)
		switch(instruction)
			if("open_notepad")
				var/txt = "\n\n\n\n"
				if(suspects.len == 3)
					txt += "  The following students have been marked for increasingly worrying behavior,\n"
					txt += "  including repeated visits to my office, insolence, and antisocial inclinations.\n"
					txt += "  Faculty members are to surveil said students on account of their misdemeanors.\n\n\n"
					txt += "  - [suspects[1]]: Villainous Behavior\n\n"
					txt += "  - [suspects[2]]: Spontaneous Aggression\n\n"
					txt += "  - [suspects[3]]: Compulsive Tendencies\n\n"
				else
					txt += "  Under my rule and discipline, I've not had any trouble with unruly students.\n"
					txt += "  However, past faculty members still cause me much pain despite their absence.\n"
					txt += "  Tanaka-Sensei especially."

				winset(src,"PrincipalPC.notepad","is-visible=true;text=\"[txt]\"")
				winset(src,"PrincipalPC.close_notepad","is-visible=true")
			if("close_notepad")
				winset(src,"PrincipalPC.notepad","is-visible=false;text=\"\"")
				winset(src,"PrincipalPC.close_notepad","is-visible=false")
			if("start_menu_toggle")
				var/visible = (winget(usr, "PrincipalPC.startmenu", "is-visible") == "true") ? 1 : 0
				winset(src,"PrincipalPC.startmenu","is-visible=[!visible ? "true" : "false"]")
				winset(src,"PrincipalPC.turnoff","is-visible=[!visible ? "true" : "false"]")
			if("shutdown")
				winset(src,"PrincipalPC.startmenu","is-visible=false")
				winset(src,"PrincipalPC.turnoff","is-visible=false")
				winset(src,"PrincipalPC.notepad","is-visible=false;text=\"\"")
				winset(src,"PrincipalPC.close_notepad","is-visible=false")
				playsound(computer.loc, 'sound/jbsounds/pcshutdown.ogg', 65)
				computer.visible_message("\icon[computer] <B>Goodbye, Lord JB.</B>")
				computer.icon_state = "computer"
				computer.desc = "Crack the code before some maniac cracks you."
				computer.set_light(0)
				computer.principal_pc_status = 1.0
				for(var/mob/M in range(1,computer))
					if(M.machine == computer)
						M.machine = null
						winshow(M,"PrincipalPC",0)
						winshow(M,"Hentai",0)
				computer = null
			if("show_hentai")
				usr << "[SMAG]Why is this on the principal's computer...?![_S]"
			if("next_hentai")
				computer.scary_counter++
				if(computer.scary_counter>3)	computer.scary_counter = 1.0
			if("prev_hentai")
				computer.scary_counter--
				if(computer.scary_counter<1)	computer.scary_counter = 3.0


	if(instruction in list("show_hentai","next_hentai","prev_hentai"))
		if(computer)
			var/fun_image
			switch(computer.scary_counter)
				if(1)	fun_image = 'icons/pc/H/H1.jpg'
				if(2)	fun_image = 'icons/pc/H/H2.jpg'
				if(3)	fun_image = 'icons/pc/H/H3.jpg'
			winset(usr, "Hentai", "image=[fun_image]")
		winshow(usr, "Hentai", computer ? 1 : 0)

	winshow(usr,"PrincipalPC",computer ? 1 : 0)

/obj/item/weapon/paper/Topic(href, href_list)
	..()
	if (href_list["roundendread"])
		if(clock && clock.hours == clock.finalHour)	src.examine()
	return

/obj/jbcomputer/Topic(href, href_list)
	..()
	if (href_list["jbchan"])
		if(output && ( (isghost(usr)) || (clock && clock.hours == clock.finalHour) ))
			usr << sound('sound/jbsounds/examine.ogg', volume=45)
			usr << output(null, "SchoolPC.output1")
			usr << output(output, "SchoolPC.output1")
			winset(usr,"SchoolPC","size=800x600")
			winshow(usr,"SchoolPC",1)
	return
/proc/message_admins(var/text, var/admin_ref = 0)
	var/rendered = "<span class=\"admin\"><B>ADMIN LOG:</B> [text]</span>"
	for (var/mob/M in world)
		if (M && M.client && M.client.holder && M.client.authenticated)
			if (admin_ref)
				M << dd_replaceText(rendered, "%admin_ref%", "\ref[M]")
			else
				M << rendered

/obj/admins/Topic(href, href_list)
	..()

	if (usr.client != src.owner)
		world << "[SBLU][usr.key] ([usr.client.address]) has attempted to override the admin panel![_S]"
		log_admin("[key_name(usr)] tried to use the admin panel without authorization.")
		return
	if(href_list["unbane"])
		UpdateTime()
		var/reason
		var/mins = 0
		var/banfolder = href_list["unbane"]
		Banlist.cd = "/base/[banfolder]"
		var/reason2 = Banlist["reason"]
		var/temp = Banlist["temp"]
		var/minutes = (Banlist["minutes"] - CMinutes)
		if(!minutes || minutes < 0) minutes = 0
		var/banned_key = Banlist["key"]
		Banlist.cd = "/base"

		switch(alert("Temporary Ban?",,"Yes","No"))
			if("Yes")
				temp = 1
				mins = input(usr,"How long (in minutes)? (Default: 1440)","Ban time",minutes ? minutes : 1440) as num
				if(!mins)
					return
				if(mins >= 525600) mins = 525599
				reason = input(usr,"Reason?","reason",reason2) as text
				if(!reason)
					return
			if("No")
				temp = 0
				reason = input(usr,"Reason?","reason",reason2) as text
				if(!reason)
					return

		log_admin("[key_name(usr)] edited [banned_key]'s ban. Reason: [reason] Duration: [GetExp(mins)]")
		message_admins("[SBLU][key_name_admin(usr)] edited [banned_key]'s ban. Reason: [reason] Duration: [GetExp(mins)][_S]", 1)
		Banlist.cd = "/base/[banfolder]"
		Banlist["reason"] << reason
		Banlist["temp"] << temp
		Banlist["minutes"] << (mins + CMinutes)
		Banlist["bannedby"] << usr.ckey
		Banlist.cd = "/base"

	if (href_list["boot2"])
		if ((src.rank in list( "Host"  )))
			var/mob/M = locate(href_list["boot2"])
			if (ismob(M))
				if ((M.client && M.client.holder && (M.client.holder.level >= src.level)))
					alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
					return
				log_admin("[key_name(usr)] booted [key_name(M)].")
				message_admins("[SBLU][key_name_admin(usr)] booted [key_name_admin(M)].[_S]", 1)
				del(M.client)

	if (href_list["removejobban"])
		if ((src.rank in list("Host"  )))
			var/t = href_list["removejobban"]
			if(t)
				log_admin("[key_name(usr)] removed [t]")
				message_admins("[SBLU][key_name_admin(usr)] removed [t][_S]", 1)
				jobban_remove(t)
				href_list["ban"] = 1 // lets it fall through and refresh

	if (href_list["newban"])
		if ((src.rank in list( "Host"  )))
			var/mob/M = locate(href_list["newban"])
			if(!ismob(M)) return
			if ((M.client && M.client.holder && (M.client.holder.level >= src.level)))
				alert("You cannot perform this action. You must be of a higher administrative rank!")
				return
			switch(alert("Temporary Ban?",,"Yes","No"))
				if("Yes")
					var/mins = input(usr,"How long (in minutes)?","Ban time",1440) as num
					if(!mins)
						return
					if(mins >= 525600) mins = 525599
					var/reason = input(usr,"Reason?","reason","Griefer") as text
					if(!reason)
						return
					AddBan(M.ckey, M.computer_id, reason, usr.ckey, 1, mins)
					M << "[SRED]<BIG><B>You have been banned by [usr.client.ckey].\nReason: [reason].</B></BIG>[_S]"
					M << "[SRED]This is a temporary ban, it will be removed in [mins] minutes.[_S]"
					log_admin("[usr.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis will be removed in [mins] minutes.")
					message_admins("[SBLU][usr.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis will be removed in [mins] minutes.[_S]")

					del(M.client)
					del(M)
				if("No")
					var/reason = input(usr,"Reason?","reason","Griefer") as text
					if(!reason)
						return
					AddBan(M.ckey, M.computer_id, reason, usr.ckey, 0, 0)
					M << "[SRED]<BIG><B>You have been banned by [usr.client.ckey].\nReason: [reason].</B></BIG>[_S]"
					M << "[SRED]This is a permanent ban.[_S]"
					log_admin("[usr.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis is a permanent ban.")
					message_admins("[SBLU][usr.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis is a permanent ban.[_S]")

					del(M.client)
					del(M)

	if (href_list["mute2"])
		if ((src.rank in list( "Host"  )))
			var/mob/M = locate(href_list["mute2"])
			if (ismob(M))
				if ((M.client && M.client.holder && (M.client.holder.level >= src.level)))
					alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
					return
				M.muted = !M.muted
				log_admin("[key_name(usr)] has [(M.muted ? "muted" : "voiced")] [key_name(M)].")
				message_admins("[SBLU][key_name_admin(usr)] has [(M.muted ? "muted" : "voiced")] [key_name_admin(M)].[_S]", 1)
				M << "You have been [(M.muted ? "muted" : "voiced")]."

	if (href_list["c_mode"])
		if ((src.rank in list( "Host"  )))
			if (ticker && ticker.mode)
				return alert(usr, "The game has already started.", null, null, null, null)
			var/dat = text({"<B>What mode do you wish to play?</B><HR>
			<A href='?src=\ref[src];c_mode2=culprit'>Slaughter High</A><br>
			<A href='?src=\ref[src];c_mode2=apostle'>Dead Apostle</A><br>
			<A href='?src=\ref[src];c_mode2=parasite'>Parasite</A><br>
			<A href='?src=\ref[src];c_mode2=distrust'>Distrust</A><br>
			<A href='?src=\ref[src];c_mode2=delirium'>Delirium</A><br>
			<A href='?src=\ref[src];c_mode2=heist'>Kokkashugi</A><br>
			<A href='?src=\ref[src];c_mode2=extended'>Extended</A><br>
			<A href='?src=\ref[src];c_mode2=random'>Random</A><br>
			<A href='?src=\ref[src];c_mode2=secret'>Secret</A><br>
			Now: [master_mode]\n"})
			usr << browse(dat, "window=c_mode")

	if (href_list["c_mode2"])
		if ((src.rank in list( "Host"  )))
			if (ticker && ticker.mode)
				return alert(usr, "The game has already started.", null, null, null, null)
			switch(href_list["c_mode2"])
				if("culprit")	master_mode = "culprit"
				if("apostle")	master_mode = "apostle"
				if("parasite")	master_mode = "parasite"
				if("distrust")	master_mode = "distrust"
				if("delirium")	master_mode = "delirium"
				if("heist")	master_mode = "heist"
				if("extended")	master_mode = "extended"
				if("random")	master_mode = "random"
				if("secret")	master_mode = "secret"
				else
			log_admin("[key_name(usr)] set the mode as [master_mode].")
			message_admins("[SBLU][key_name_admin(usr)] set the mode as [master_mode].[_S]", 1)
			world << "[SBLU]<b>The mode is now: [master_mode]</b>[_S]"

			world.save_mode(master_mode)

	if (href_list["forcespeech"])
		if ((src.rank in list( "Host"  )))
			var/mob/M = locate(href_list["forcespeech"])
			if (ismob(M))
				var/speech = input("What will [key_name(M)] say?.", "Force speech", "")
				if(!speech)
					return
				M.say(speech)
				if(istype(M,/mob/new_player))	M.ooc(speech)
				speech = copytext(sanitize(speech), 1, MAX_MESSAGE_LEN)
				log_admin("[key_name(usr)] forced [key_name(M)] to say: [speech]")
				message_admins("[SBLU][key_name_admin(usr)] forced [key_name_admin(M)] to say: [speech][_S]")
		else
			alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
			return

	if (href_list["revive"])
		if ((src.rank in list( "Host"  )))
			var/mob/M = locate(href_list["revive"])
			if (ismob(M))
				if(isghost(M))
					alert("Cannot revive a ghost")
					return
				M.revive()
				message_admins("[SRED]Admin [key_name_admin(usr)] healed / revived [key_name_admin(M)]![_S]", 1)
				log_admin("[key_name(usr)] healed / Rrvived [key_name(M)]")
				return
		else
			alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
			return

// Now isn't that much better? IT IS NOW A PROC, i.e. kinda like a big panel like unstable

	if (href_list["adminplayeropts"])
		var/mob/M = locate(href_list["adminplayeropts"])
		var/dat = "<html><head><title>Options for [M.key]</title></head>"
		var/foo = "\[ "
		if (ismob(M) && M.client)
			if(!istype(M, /mob/new_player))
				foo += "<A HREF='?src=\ref[src];revive=\ref[M]'>Heal/Revive</A> | "
			else
				foo += "<B>Hasn't Entered Game</B> | "
			foo += "<A HREF='?src=\ref[src];forcespeech=\ref[M]'>Say</A> | "
			foo += "<A href='?src=\ref[src];mute2=\ref[M]'>Mute: [(M.muted ? "Muted" : "Voiced")]</A> | "
			foo += "<A href='?src=\ref[src];boot2=\ref[M]'>Boot</A> | "
		foo += "<A href='?src=\ref[src];jumpto=\ref[M]'>Jump to</A> | "
		foo += "<A href='?src=\ref[src];newban=\ref[M]'>Ban</A> \]"
		dat += "<body>[foo]</body></html>"
		usr << browse(dat, "window=adminplayeropts;size=480x100")

	if (href_list["jumpto"])
		if(( src.level in list(6, 5, 4) ) || ((src.level in list(3, 2)) && (src.state == 2)))
			var/mob/M = locate(href_list["jumpto"])
			usr.client.jumptomob(M)
		else
			alert("You are not a high enough administrator or you aren't observing!")

	if (href_list["traitor"])
		if(!ticker || !ticker.mode)
			alert("The game hasn't started yet!")
			return
		var/mob/M = locate(href_list["traitor"])
		if(M.mind in ticker.mode.traitors)
			var/datum/mind/antagonist = M.mind
			var/t = ""
			for(var/datum/objective/OB in antagonist.objectives)
				t += "[OB.explanation_text]\n"
			if(antagonist.objectives.len == 0)
				t = "None defined."
			alert("Is a Traitor. Objective(s):\n[t]", "[M.key]")
			return

		if(ishuman(M))
			var/traitorize = alert("Is not a traitor, make Traitor?", "Traitor", "Yes", "Cancel")
			if(traitorize == "Cancel")
				return
			if(traitorize == "Yes")
				traitorize(M,,1)
		else
			alert("Cannot make this mob a traitor")
	if (href_list["create_object"])
		if (src.rank in list( "Host"))
			return create_object(usr)
		else
			alert("You are not a high enough administrator! Sorry!!!!")

	if (href_list["create_turf"])
		if (src.rank in list("Host"))
			return create_turf(usr)
		else
			alert("You are not a high enough administrator! Sorry!!!!")
	if (href_list["create_mob"])
		if (src.rank in list( "Host"))
			return create_mob(usr)
		else
			alert("You are not a high enough administrator! Sorry!!!!")

	if (href_list["chgadlvl"])
		var/rank = href_list["chgadlvl"]
		var/client/C = locate(href_list["client4ad"])
		if(rank == "Remove")
			C.clear_admin_verbs()
			C.update_admins(null)
			log_admin("[key_name(usr)] has removed [C]'s adminship")
			message_admins("[key_name_admin(usr)] has removed [C]'s adminship", 1)
			admins.Remove(C.ckey)
		else
			C.clear_admin_verbs()
			C.update_admins(rank)
			log_admin("[key_name(usr)] has made [C] a [rank]")
			message_admins("[key_name_admin(usr)] has made [C] a [rank]", 1)
			admins[C.ckey] = rank


	if (href_list["object_list"])
		if (src.rank in list("Host"))
			if (src.state == 2 || (src.rank in list("Host")))
				var/atom/loc = usr.loc

				var/dirty_paths
				if (istext(href_list["object_list"]))
					dirty_paths = list(href_list["object_list"])
				else if (istype(href_list["object_list"], /list))
					dirty_paths = href_list["object_list"]

				var/paths = list()
				var/removed_paths = list()
				for (var/dirty_path in dirty_paths)
					var/path = text2path(dirty_path)
					if (!path)
						removed_paths += dirty_path
					else if (!ispath(path, /obj) && !ispath(path, /turf) && !ispath(path, /mob))
						removed_paths += dirty_path
					else if (ispath(path, /mob) && !(src.rank in list("Host")))
						removed_paths += dirty_path
					else
						paths += path

				if (!paths)
					return
				else if (length(paths) > 5)
					alert("Select less object types.")
					return
				else if (length(removed_paths))
					alert("Removed:\n" + dd_list2text(removed_paths, "\n"))

				var/list/offset = dd_text2list(href_list["offset"],",")
				var/number = dd_range(1, 100, text2num(href_list["object_count"]))
				var/X = offset.len > 0 ? text2num(offset[1]) : 0
				var/Y = offset.len > 1 ? text2num(offset[2]) : 0
				var/Z = offset.len > 2 ? text2num(offset[3]) : 0

				for (var/i = 1 to number)
					switch (href_list["offset_type"])
						if ("absolute")
							for (var/path in paths)
								new path(locate(0 + X,0 + Y,0 + Z))

						if ("relative")
							if (loc)
								for (var/path in paths)
									new path(locate(loc.x + X,loc.y + Y,loc.z + Z))
							else
								return

				if (number == 1)
					log_admin("[key_name(usr)] created a [english_list(paths)]")
					for(var/path in paths)
						if(ispath(path, /mob))
							message_admins("[key_name_admin(usr)] created a [english_list(paths)]", 1)
							break
				else
					log_admin("[key_name(usr)] created [number]ea [english_list(paths)]")
					for(var/path in paths)
						if(ispath(path, /mob))
							message_admins("[key_name_admin(usr)] created [number]ea [english_list(paths)]", 1)
							break
				return
			else
				alert("You cannot spawn items right now.")
				return


/obj/admins/proc/player()
	var/dat = "<html><head><title>Player Menu</title></head>"
	dat += "<body><table border=1 cellspacing=5><B><tr><th>Name</th><th>Real Name</th><th>Key</th><th>Options</th><th>PM</th><th>Traitor?</th></tr></B>"
	var/list/mobs = sortmobs()

	for(var/mob/M in mobs)
		if(M.ckey)
			dat += "<tr><td>[M.name]</td>"
			if(ishuman(M))					dat += "<td>[M.real_name]</td>"
			if(istype(M, /mob/new_player))	dat += "<td>New Player</td>"
			if(isghost(M))					dat += "<td>Ghost</td>"
			dat += {"<td>[(M.client ? M.client : "No client")]</td>
			<td align=center><A HREF='?src=\ref[src];adminplayeropts=\ref[M]'>X</A></td>
			<td align=center><A href='?src=\ref[usr];priv_msg=\ref[M]'>PM</A></td>
			<td align=center><A HREF='?src=\ref[src];traitor=\ref[M]'>[checktraitor(M) ? "<font color=red>" : "<font>"]Traitor?</font></A></td></tr>
			"}

	dat += "</table></body></html>"

	usr << browse(dat, "window=players;size=540x480")


/obj/admins/proc/Jobbans()

	if ((src.rank in list( "Host"  )))
		var/dat = "<B>Job Bans!</B><HR><table>"
		for(var/t in jobban_keylist)
			dat += "<tr><td><A href='?src=\ref[src];removejobban=[t]'>[t]</A></td></tr>"
		dat += "</table>"
		usr << browse(dat, "window=ban;size=400x400")

/obj/admins/proc/Game()

	var/dat = "<HTML><BODY>"
	var/lvl = 0
	switch(src.rank)
		if("Host")	lvl = 7

	dat += "<center><B>Game Panel</B></center><hr>\n"

	if(lvl > 0)

		dat += "<A href='?src=\ref[src];c_mode=1'>Change Game Mode</A><br>"

	dat += "<BR>"

	if(lvl >= 3 )
		dat += "<A href='?src=\ref[src];create_object=1'>Create Object</A><br>"
		dat += "<A href='?src=\ref[src];create_turf=1'>Create Turf</A><br>"
	if(lvl >= 5)
		dat += "<A href='?src=\ref[src];create_mob=1'>Create Mob</A><br>"
	dat += "<BODY></HTML>"
	usr << browse(dat, "window=admin2;size=210x180")
	return


/obj/admins/proc/announce()
	set category = "Special Verbs"
	set name = "Announce"
	set desc="Announce your desires to the world"
	var/message = input("Global message to send:", "Admin Announce", null, null)  as message
	if (message)
		world << "[SBLU]<b>[usr.client.stealth ? "Administrator" : usr.key] Announces:</b>\n \t [message][_S]"
		world << sound('sound/jbsounds/announcement.ogg', volume=50)
		log_admin("Announce: [key_name(usr)] : [message]")

/obj/admins/proc/toggleooc()
	set category = "Special Verbs"
	set desc="Toggle OOC"
	set name="Toggle OOC"
	ooc_allowed = !( ooc_allowed )
	if (ooc_allowed)
		world << "<B>The OOC channel has been globally enabled!</B>"
	else
		world << "<B>The OOC channel has been globally disabled!</B>"
	log_admin("[key_name(usr)] toggled OOC.")
	message_admins("[key_name_admin(usr)] toggled OOC.", 1)

/obj/admins/proc/startnow()
	set category = "Special Verbs"
	set desc="Start the round RIGHT NOW"
	set name="Start Now"
	if(!ticker)
		alert("Unable to start the game as it is not set up.")
		return
	if(ticker.current_state == GAME_STATE_PREGAME)
		ticker.current_state = GAME_STATE_SETTING_UP
		log_admin("[usr.key] has started the game.")
		message_admins("<font color='blue'>[usr.key] has started the game.</font>")
		return 1
	else
		alert("Game has already started.")
		return 0

/obj/admins/proc/toggleaban()
	set category = "Special Verbs"
	set desc="Respawn basically"
	set name="Toggle Respawn"
	abandon_allowed = !( abandon_allowed )
	if (abandon_allowed)
		world << "<B>You may now respawn.</B>"
	else
		world << "<B>You may no longer respawn :(</B>"
	message_admins("[SBLU][key_name_admin(usr)] toggled respawn to [abandon_allowed ? "On" : "Off"].[_S]", 1)
	log_admin("[key_name(usr)] toggled respawn to [abandon_allowed ? "On" : "Off"].")
	world.update_status()

/obj/admins/proc/togglelatejoin()
	set category = "Special Verbs"
	set desc="Disables or enables joining after roundstart"
	set name="Toggle Latejoin"
	config.latejoin = !config.latejoin
	world << "<B>You may no[config.latejoin ? "w" : " longer"] latejoin.</B>"
	message_admins("[SBLU][key_name_admin(usr)] toggled latejoining to [config.latejoin ? "On" : "Off"].[_S]", 1)
	log_admin("[key_name(usr)] toggled latejoining to [config.latejoin ? "On" : "Off"].")
	world.update_status()

/obj/admins/proc/togglelastround()
	set category = "Special Verbs"
	set name="Toggle Last Round"
	var/list/L = list("Nope", "Today's Last", "Fragment's last")
	var/choice = input("Is it the last round?","Toggle Last Round", L[last_round+1]) as null|anything in L
	if(choice)
		last_round = L.Find(choice)-1
		message_admins("[SBLU][key_name_admin(usr)] toggled <I>last_round</I> to [last_round] ([choice]).[_S]", 1)
		log_admin("[key_name(usr)] toggled last_round to [choice].")

/obj/admins/proc/delay()
	set category = "Special Verbs"
	set desc="Delay the game start"
	set name="Delay"
	if(ticker && ticker.current_state == GAME_STATE_PREGAME)	going = !going
	else											alert("Something Went Wrong.. Try again!")
	if (!going)
		world << "<b>The game start has been delayed.</b>"
		log_admin("[key_name(usr)] delayed the game.")
	else
		world << "<b>The game will start soon.</b>"
		log_admin("[key_name(usr)] removed the delay.")

/obj/admins/proc/immreboot()
	set category = "Special Verbs"
	set desc="Reboots the server post haste"
	set name="Immediate Reboot"

	if( alert("Reboot server?",,"Yes","No") == "No")	return
	world << "[SRED]<b>Rebooting world!</b>[_S] [SBLU]Initiated by [usr.client.stealth ? "Administrator" : usr.key]![_S]"
	log_admin("[key_name(usr)] initiated an immediate reboot.")
	world.Reboot()

/mob/proc/revive()
	if(src.client)	src.client.color = null
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		for(var/A in H.organs)
			var/datum/organ/external/affecting = null
			if(!H.organs[A])    continue
			affecting = H.organs[A]
			if(!istype(affecting, /datum/organ/external))    continue
			affecting.heal_damage(1000, 1000)    //fixes getting hit after ingestion, killing you when game updates organ health
		H.UpdateDamageIcon()
	src.fireloss = 0
	src.toxloss = 0
	src.bruteloss = 0
	src.oxyloss = 0
	src.paralysis = 0
	src.stunned = 0
	src.weakened =0
	src.health = 100
	src.updatehealth()
	src.buckled = initial(src.buckled)
	src.handcuffed = initial(src.handcuffed)
	if(src.stat > 1) src.stat=0
	return

/proc/checktraitor(mob/M as mob)
	if(!ticker || !ticker.mode)	return 0
	if(M.mind in ticker.mode.traitors)	return 1
	return 0

/obj/admins/proc/traitorize(mob/M as mob, var/objective, var/mode)
	//mode = 1 for normal traitorise, mode = 0 for traitor_all
	if ((src.rank in list("Host")))
		if(M.stat == 2 || !(M.client))
			alert("Person is dead or not logged in or hasn't started yet. Be nice")
			return
		if(checktraitor(M))
			alert("Already a traitor.")
			return
		if(!objective)
			objective = input("What should the objective be?")
		if (ishuman(M))
			ticker.mode.traitors += M.mind
			M.verbs += /mob/living/carbon/human/proc/Call_Kuromaru
			M.mind.special_role = "traitor"
			M << "<B>You are the Culprit.</B> [SRED](You can now summon Kuromaru.)[_S]"

			if(objective)
				var/datum/objective/custom_objective = new(objective)
				custom_objective.owner = M.mind
				M.mind.objectives += custom_objective

				var/obj_count = 1
				for(var/datum/objective/OBJ in M.mind.objectives)
					M << "<B>Objective #[obj_count]</B>: [OBJ.explanation_text]"
					obj_count++

			if(mode)
				log_admin("[key_name(usr)] has made [key_name(M)] a traitor.")
				message_admins("[SBLU][key_name_admin(usr)] has made [key_name_admin(M)] a traitor. Objective is: [objective][_S]", 1)
	else
		alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
		return





/obj/admins/proc/spawn_atom(var/object as text)
	set category = "Special Verbs"
	set desc="(atom path) Spawn an atom"
	set name="Spawn"

	if(usr.client.holder.rank == "Host")
		var/list/types = typesof(/atom)

		var/list/matches = new()

		for(var/path in types)
			if(findtext("[path]", object))
				matches += path

		if(matches.len==0)
			return

		var/chosen
		if(matches.len==1)
			chosen = matches[1]
		else
			chosen = input("Select an atom type", "Spawn Atom", matches[1]) as null|anything in matches
			if(!chosen)
				return

		new chosen(usr.loc)

		log_admin("[key_name(usr)] spawned [chosen] at ([usr.x],[usr.y],[usr.z])")


	else
		alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
		return
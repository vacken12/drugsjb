mob/new_player
	var/datum/preferences/preferences
	var/ready = 0
	var/obj/screen/ready_button = null

	invisibility = 100
	mouse_opacity = 0
	anchored = 1
	density = 0
	canmove = 0
	stat = 2

	Login()
		..()

		src.verbs -= /mob/verb/add_memory
		src.verbs -= /mob/verb/memory

		if(!preferences)	preferences = new

		if(!mind)
			mind = new
			mind.key = key
			mind.current = src
			mind.assigned_role = "Student"

		var/starting_loc = pick(newplayer_start)
		src.loc = starting_loc
		src.sight |= SEE_TURFS
		var/list/watch_locations = list()
		for(var/obj/landmark/landmark in world)	if(landmark.tag == "landmark*new_player")	watch_locations += landmark.loc

		if(client)	winset(src, null, "mainwindow.input.command=\"\"")

		if(client && client.screen)
			client.screen.Cut()
			var/obj/screen/menubutton/ready/RDY = new/obj/screen/menubutton/ready(null)
			RDY.check_latejoin()
			src.ready_button = RDY
			src.client.screen += list(RDY,new/obj/screen/menubutton/setup(null),new/obj/screen/menubutton/observe(null))

		if(watch_locations.len>0)	loc = pick(watch_locations)

		if(!preferences.savefile_load(src, 0))	preferences.ShowChoices(src)


	Logout()
		ready = 0
		..()
		return

	Stat()
		..()
		statpanel("Status")
		if(client.statpanel=="Status" && ticker)
			stat("Game Mode:    [ticker.hide_mode ? "Secret" : master_mode]", null)

			if(ticker.current_state == GAME_STATE_PREGAME)
				stat("Time To Start:  [going ? ticker.pregame_timeleft : "DELAY"]", null)
				stat("-------------[ticker.playercount] players-------------", null)
				for(var/mob/new_player/player in world)	if(player.client)	stat("[player.key]", (player.ready)?("(Playing)"):(null))

	Topic(href, href_list[])
		..()
		if(href_list["preferences"])
			if(src != usr)
				message_admins("[usr.key] ([usr.client.address]) tried to access someone else's character setup.")
				return
			if(ready && !href_list["dir"])	return
			preferences.process_link(src, href_list)

	proc/AttemptLateSpawn(rank, maxAllowed)
		var/mob/living/carbon/human/character = create_character()
		character.Equip_Rank(rank)

		del(src)

	proc/create_character()
		var/mob/new_character
		if(mind && mind.special_role == "Grey Noise")
			new_character = new/mob/noise(src.loc)
			if(src.client)
				if(src.client.screen)	src.client.screen.Cut()
				src.client.color = "#000000"
				animate(src.client, color=null, time=120, easing = SINE_EASING)
		else
			new_character = new/mob/living/carbon/human(src.loc)
			preferences.copy_to(new_character)

		src.client.play_lobby_music(0)
		close_spawn_windows()
		mind.transfer_to(new_character)

		return new_character

	proc/ready()
		if (!src.client || src.ready)	return
		if (config.enable_authentication && !src.client.authorize() && !src.client.authenticated)	return
		src.ready = 1
		src.ready_button.icon_state = "readied"
		src.ready_button.MouseExited()

	Move()
		return 0


	proc/close_spawn_windows()
		src << browse(null, "window=preferences")


/obj/screen/menubutton
	name = ""
	icon = 'icons/misc/fullscreen2.dmi'
	layer = 91
	alpha = 160
	color = "#404040"

	New()
		..()
		underlays += icon(src.icon,"bg")

	MouseEntered(location,control,params)
		..()
		if(src.icon_state == "readied")	return
		var/sound/S = sound('sound/jbsounds/buttonhover.ogg', volume=50)
		S.environment = -2
		usr << S
		var/matrix/M = matrix()
		M.Scale(1.1)
		animate(src, transform = M, color=(icon_state == "toolate") ? "#FF0000" : null, alpha=255, time = 3, easing = SINE_EASING)

	MouseExited(location,control,params)
		..()
		animate(src, transform = null, color=initial(color), alpha=initial(alpha), time = 3, easing = SINE_EASING)

/obj/screen/menubutton/setup
	icon_state = "setup"
	screen_loc = "1:16,1:85"
	Click()
		if(istype(usr,/mob/new_player) && usr.client && usr.client.screen && (locate(src) in usr.client.screen))
			var/mob/new_player/NP = usr
			var/sound/S = sound('sound/jbsounds/buttonclick.ogg', volume=50)
			S.environment = -2
			NP << S
			if(NP.preferences)	NP.preferences.ShowChoices(NP)

/obj/screen/menubutton/ready
	icon_state = "ready"
	screen_loc = "1:16,1:50"

	Click()
		check_latejoin()
		if(istype(usr,/mob/new_player))
			var/mob/new_player/NP = usr
			var/sound/S = sound('sound/jbsounds/buttondeny.ogg', volume=50)
			S.environment = -2
			NP << S
			switch(src.icon_state)
				if("toolate")		NP << "[SRED]<I>The gates have already been closed.</I>[_S]"
				if("latejoin")		if(config.latejoin)	NP.AttemptLateSpawn("Student", 10000)
				if("ready")			if(NP.ready_button && NP.ready_button == src)	NP.ready()
				if("readied")		NP << "[SRED]<I>You are readied.</I>[_S]"

	MouseEntered(location,control,params)
		check_latejoin()
		..()

	MouseExited(location,control,params)
		check_latejoin()
		..()

	proc/check_latejoin()
		if(!(!ticker || ticker.current_state <= GAME_STATE_PREGAME))	src.icon_state = (config.latejoin) ? "latejoin" : "toolate"

/obj/screen/menubutton/observe
	icon_state = "observe"
	screen_loc = "1:16,1:15"
	Click()
		if(istype(usr,/mob/new_player) && usr.client && usr.client.screen && (locate(src) in usr.client.screen))
			var/mob/new_player/NP = usr
			NP << sound('sound/jbsounds/buttonclick.ogg', volume=20)
			if(alert(NP,"Are you sure you wish to observe? You will not be able to play this round!","Player Setup","Yes","No") == "Yes")
				if(!NP || !usr)	return
				if(!NP.client)	return
				NP.client.screen.Cut()
				NP.client.play_lobby_music(0)
				NP.close_spawn_windows()
				NP << sound('sound/jbsounds/roundstart_hunter.ogg', volume=60)
				var/obj/O = locate("landmark*Observer-Start")
				var/mob/dead/observer/observer = new()
				observer.verbs -= /mob/verb/add_memory
				observer.verbs -= /mob/verb/memory
				observer.loc = O.loc
				observer.key = NP.key
				observer.real_name = NP.preferences.real_name
				observer.name = observer.real_name
				observer.client.color = "#000000"
				animate(observer.client, color=null, time=40, easing = SINE_EASING)
				del(NP)



client/verb/Ambience_Volume()
	set name = "Ambience Volume"
	set category = "Settings"

	src << sound('sound/jbsounds/buttonhover.ogg', volume=50)
	var/new_vol = input(usr,"Currently at [ambience_volume].","0-100") as null|num
	if(isnum(new_vol))
		src.ambience_volume = max(0,min(100,new_vol))
		var/sound/S = sound(looping_ambience, repeat = 1, wait = 0, volume = ambience_volume, channel = C_AMBIENCE)
		for(var/sound/SND in SoundQuery())
			if(SND.channel == C_AMBIENCE)
				S.offset = SND.offset
				S.status |= SOUND_UPDATE
		usr << S
	return

/mob/new_player/verb/lobby_music_toggle()
	set name = "Toggle Lobby Music"
	set category = "Settings"

	if(client)
		client.lobby_music = !client.lobby_music
		client.play_lobby_music(client.lobby_music)
		src << "[SBLU]<I>You will </I>[_S]<B>no[client.lobby_music ? "w" : " longer"] hear</B>[SBLU]<I> music in the game lobby.</I>[_S]"

client/verb/listen_ooc()
	set name = "(Un)Mute OOC"
	set category = "Settings"

	src.listen_ooc = !src.listen_ooc
	src << "[SBLU]<I>You will </I>[_S]<B>no[listen_ooc ? "w" : " longer"] receive</B>[SBLU]<I> OOC messages.</I>[_S]"

client/verb/toggle_runetext()
	set name = "Toggle Text Over Head"
	set category = "Settings"

	seeing_runetext = !seeing_runetext

	if(seeing_runetext)
		var/L = pick("Your username has been added to the <B>Horrible Players</B> list.","You have been marked as a <B>Rule 0 Breaker</B>.",\
"You have unlocked: <B>TURBO FRAGMENT SICKNESS</B>","You will now broadcast your IP address.","You have opted out of future <B>JB World</B> \
playtests.","Now sending <B>drones</B> to <B>[address]</B>.","Your death will soon be processed.","Your input has been logged and forwarded.",\
"Enabled <B>[pick("Rape","Hell")] Difficulty</B>.","You will no longer roll special roles.")
		src << "[SRED]<I>[L]</I>[_S]"
		src << sound('sound/jbsounds/buttondeny.ogg', volume=50)
	else
		src << "[SBLU]<I>You will resume playing [_S]<B>JB High</B>[SBLU] as intended.</I>[_S]"
		src << "[SCYA]<I>All database alterations have been reverted.</I>[_S]"
		src << sound('sound/jbsounds/buttonclick.ogg', volume=40)

client/verb/Screenshot_Name()
	set name = "Save Screenie As"
	set category = "Settings"
	src << sound('sound/jbsounds/camera.ogg', volume=40)
	winset(src, null, "command=.screenshot")

client/verb/Screenshot_Auto()
	set name = "Save Auto-Screenie"
	set category = "Settings"
	src << sound('sound/jbsounds/camera.ogg', volume=40)
	winset(src, null, "command=\".screenshot auto\"")

client/verb/Toggle_Fullscreen()
	set name = "Toggle Fullscreen"
	set category = "Settings"

	src << sound('sound/jbsounds/buttonclick2.ogg', volume=40)
	if(winget(src, "mainwindow", "titlebar") == "true")
		winset(src, "mainwindow", "titlebar=false;")
		winset(src, "mainwindow", "is-maximized=false;")
		winset(src, "mainwindow", "is-maximized=true;")
	else
		winset(src, "mainwindow", "titlebar=true;")
		winset(src, "mainwindow", "is-maximized=false;")
		winset(src, "mainwindow", "is-maximized=true;")

client/verb/Icon_Size()
	set name = "Toggle Icon Size"
	set category = "Settings"

	src << sound('sound/jbsounds/buttonclick.ogg', volume=40)
	var/X = input(usr, "Choose your preferred icon size.", "Toggle Icon Size", null) as null|anything in \
	list("32x32","64x64 (Unstable)","Stretch to Fit")

	switch(X)
		if("32x32")				winset(src, null, "mapwindow.map.icon-size=32")
		if("64x64 (Unstable)")	winset(src, null, "mapwindow.map.icon-size=64")
		if("Stretch to Fit")	winset(src, null, "mapwindow.map.icon-size=0")
		else	return
	src << "[SBLU]<I>Changed to: [_S]<B>[X]</B></I>"
	src << sound('sound/jbsounds/buttonclick2.ogg', volume=40)


client/verb/tab(X as text)
	set hidden = 1

	if(X == "true")
		winset(src, "mainwindow.input", "border=line;background-color=#000000;")
		winset(src, "mainwindow", "macro=hotkeymode;")
		winset(src, "mainwindow.hotkey_toggle", "is-checked=true;")
		winset(src, "mainwindow.mainvsplit", "focus=true;")
	else
		winset(src, "mainwindow.input", "border=sunken;background-color=#803030;focus=false;")
		winset(src, "mainwindow", "macro=macro;")
		winset(src, "mainwindow.hotkey_toggle", "is-checked=false;")
		winset(src, "mainwindow.input", "focus=true;")
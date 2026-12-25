/client/proc/update_admins(var/rank)

	if(!src.holder)
		src.holder = new /obj/admins(src)

	src.holder.rank = rank

	if(!src.holder.state)
		var/state = alert("Which state do you the admin to begin in?", "Admin-state", "Play", "Observe", "Neither")
		if(state == "Play")
			src.holder.state = 1
			src.admin_play()
			return
		else if(state == "Observe")
			src.holder.state = 2
			src.admin_observe()
			return
		else
			del(src.holder)
			return

	switch (rank)
		if ("Host")
			src.holder.level = 6
			src.verbs += /client/proc/cmd_admin_delete
			src.verbs += /client/proc/debug_variables
			src.verbs += /client/proc/cmd_modify_object_variables
			src.verbs += /client/proc/cmd_modify_ticker_variables
			src.verbs += /client/proc/cmd_admin_pm
			src.verbs += /client/proc/cmd_admin_say
			src.verbs += /client/proc/play_sound
			src.verbs += /client/proc/play_sound_local
			src.verbs += /client/proc/cmd_admin_gib
			src.verbs += /client/proc/jumptomob
			src.verbs += /client/proc/Jump
			src.verbs += /client/proc/jumptoturf
			src.verbs += /client/proc/cmd_admin_rejuvenate
			src.verbs += /client/proc/show_image_to_all
			src.verbs += /client/proc/ao_oni
			src.verbs += /client/proc/whitelist
			src.verbs += /client/proc/cmd_admin_mute
			src.verbs += /client/proc/cmd_admin_drop_everything
			src.verbs += /client/proc/Getmob
			src.verbs += /client/proc/cmd_admin_subtle_message
			src.verbs += /client/proc/toggle_view_range
			src.verbs += /obj/admins/proc/announce				//global announce
			src.verbs += /obj/admins/proc/toggleooc				//toggle ooc
			src.verbs += /obj/admins/proc/toggleaban			//abandon mob
			src.verbs += /obj/admins/proc/delay					//game start delay
			src.verbs += /obj/admins/proc/togglelastround		//toggle last round
			src.verbs += /obj/admins/proc/immreboot				//immediate reboot
			src.verbs += /obj/admins/proc/startnow				//start now
			src.verbs += /obj/admins/proc/togglelatejoin		//toggle latejoining

		if ("Banned")
			del(src)
			return

		else
			del(src.holder)
			return

	if (src.holder)
		src.holder.owner = src
		if (src.holder.level > -1)
			src.verbs += /client/proc/admin_play
			src.verbs += /client/proc/admin_observe
			src.verbs += /client/proc/game_panel
			src.verbs += /client/proc/player_panel

/client/proc/clear_admin_verbs()
	src.verbs -= /client/proc/debug_variables
	src.verbs -= /client/proc/cmd_modify_object_variables
	src.verbs -= /client/proc/cmd_modify_ticker_variables
	src.verbs -= /client/proc/cmd_admin_pm
	src.verbs -= /client/proc/cmd_admin_say
	src.verbs -= /client/proc/play_sound
	src.verbs -= /client/proc/cmd_admin_gib
	src.verbs -= /client/proc/Jump
	src.verbs -= /client/proc/cmd_admin_rejuvenate
	src.verbs -= /client/proc/cmd_admin_delete
	src.verbs -= /client/proc/cmd_admin_mute
	src.verbs -= /client/proc/cmd_admin_drop_everything
	src.verbs -= /client/proc/jumptomob
	src.verbs -= /client/proc/Getmob
	src.verbs -= /obj/admins/proc/immreboot				//immediate reboot
	src.verbs -= /obj/admins/proc/announce				//global announce
	src.verbs -= /obj/admins/proc/toggleooc				//toggle ooc
	src.verbs -= /obj/admins/proc/startnow				//start now
	src.verbs -= /obj/admins/proc/toggleaban			//abandon mob
	src.verbs -= /obj/admins/proc/delay					//game start delay
	src.verbs -= /client/proc/game_panel
	src.verbs -= /client/proc/player_panel
	src.verbs -= /client/proc/admin_play
	src.verbs -= /client/proc/admin_observe

	src.verbs -= /client/proc/toggle_view_range

	if(src.holder)	src.holder.level = 0


/client/proc/admin_observe()
	set category = "Admin"
	set name = "Set Observe"
	if(!src.holder)
		alert("You are not an admin")
		return

	src.verbs -= /client/proc/admin_play
	spawn( 1200 )
		src.verbs += /client/proc/admin_play
	var/rank = src.holder.rank
	clear_admin_verbs()
	src.holder.state = 2
	update_admins(rank)
	if(!isghost(src.mob))	src.mob.ghostize()
	src << "[SBLU]You are now observing[_S]"

/client/proc/admin_play()
	set category = "Admin"
	set name = "Set Play"
	if(!src.holder)
		alert("You are not an admin")
		return
	src.verbs -= /client/proc/admin_observe
	spawn( 1200 )
		src.verbs += /client/proc/admin_observe
	var/rank = src.holder.rank
	clear_admin_verbs()
	src.holder.state = 1
	update_admins(rank)
	if(isghost(src.mob))	src.mob:reenter_corpse()
	src << "[SBLU]You are now playing[_S]"

/client/proc/player_panel()
	set name = "Player Panel"
	set category = "Admin"
	if (src.holder)
		src.holder.player()
	return

/client/proc/game_panel()
	set name = "Game Panel"
	set category = "Admin"
	if (src.holder)
		src.holder.Game()
	return
/mob/Login()
	winset(src, null, "mainwindow.title=\"JB High: [subtitle]\"")
	if (src.hud_used)	del(src.hud_used)
	src.hud_used = new/obj/hud( src )
	src.next_move = 1
	src.sight |= SEE_SELF
	world.update_status()

	if(src.client)
		log_access("Login: [key_name(src)] from [src.client.address ? src.client.address : "localhost"]")
		src.lastKnownIP = src.client.address
		src.computer_id = src.client.computer_id
		if (config.log_access)
			for (var/mob/M in world)
				if(M.client && M.client.address == src.client.address)
					log_access("Notice: [key_name(src)] has same IP address as [key_name(M)]")
					message_admins("[SRED]<B>Notice: </B>[_S][SBLU]<A href='?src=\ref[usr];priv_msg=\ref[src]'>[key_name_admin(src)]</A> has the same IP address as <A href='?src=\ref[usr];priv_msg=\ref[M]'>[key_name_admin(M)]</A>[_S]", 1)
				else if (M.lastKnownIP && M.lastKnownIP == src.client.address && M.ckey != src.ckey && M.key)
					log_access("Notice: [key_name(src)] has same IP address as [key_name(M)] did ([key_name(M)] is no longer logged in).")
					message_admins("[SRED]<B>Notice: </B>[_S][SBLU]<A href='?src=\ref[usr];priv_msg=\ref[src]'>[key_name_admin(src)]</A> has the same IP address as [key_name_admin(M)] did ([key_name_admin(M)] is no longer logged in).[_S]", 1)
				if(M.client && M.client.computer_id == src.client.computer_id)
					log_access("Notice: [key_name(src)] has same computer ID as [key_name(M)]")
					message_admins("[SRED]<B>Notice: </B>[_S][SBLU]<A href='?src=\ref[usr];priv_msg=\ref[src]'>[key_name_admin(src)]</A> has the same[_S][SRED]<B>computer ID</B>[_S][SBLU] as <A href='?src=\ref[usr];priv_msg=\ref[M]'>[key_name_admin(M)]</A>[_S]", 1)
				else if (M.computer_id && M.computer_id == src.client.computer_id && M.ckey != src.ckey && M.key)
					log_access("Notice: [key_name(src)] has same computer ID as [key_name(M)] did ([key_name(M)] is no longer logged in).")
					message_admins("[SRED]<B>Notice: </B>[_S][SBLU]<A href='?src=\ref[usr];priv_msg=\ref[src]'>[key_name_admin(src)]</A> has the same[_S][SRED]<B>computer ID</B>[_S][SBLU] as [key_name_admin(M)] did ([key_name_admin(M)] is no longer logged in).[_S]", 1)

		if(src.client.holder && client.byond_version >= 516)	winset(client, null, list("browser-options"="find,refresh,byondstorage"))
		if(istype(src,/mob/new_player))	src.client.play_lobby_music(src.client.lobby_music)
		if(isnoise(src))				src << sound('sound/jbsounds/grey_noise.ogg', repeat=1, wait=0, volume=10, channel=C_GREY)
	..()

/mob/Logout()
	log_access("Logout: [key_name(src)]")

	..()

	return 1
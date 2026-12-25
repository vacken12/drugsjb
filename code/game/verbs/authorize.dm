var/list/whitelisted_ckeys = list()

/client/proc/authorize()
	set name = "Authorize"

	if(!config.enable_authentication)
		src.authenticated = 1
		return 1

	if (src.authenticating)	return

	src.authenticating = 1

	if(src.key in whitelisted_ckeys || !config.enable_authentication)
		src.verbs -= /client/proc/authorize
		src.authenticated = 1
	else
		src << sound('sound/jbsounds/pcwrong.ogg',channel=C_UI)
		src << "<B><BR><CENTER><FONT COLOR=RED SIZE=3>A Million Apologies!!! You are not eligible to enter JB HIGH!</FONT><BR><BR>\
		Applications may currently only be sent through Discord.<BR>If you're curious, observe the game or click the red Guide button.<BR>\
		When choosing to observe, remember to stay in character.</CENTER></B>"
		src.authenticated = 0

	src.authenticating = 0
	return authenticated

/client/proc/whitelist()
	set category = "Debug"
	set name = "Whitelist"

	var/list/online_keys = list()
	for(var/mob/M in world)	if(M.key && M.client)	online_keys += M.key

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/dat = "<HTML><HEAD><STYLE>hr{border: 1px dashed silver;}\
body{font-size:14px;background-color:black;color:red;font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY>"
	for(var/A in whitelisted_ckeys)	dat += " - <FONT COLOR=[online_keys.Find(A) == 0 ? "RED" : "GREEN"]>[A]</FONT> \
	<a href='?src=\ref[src];remove_whitelist=[A]'>(Remove)</a><BR>"
	dat += "<HR><a href='?src=\ref[src];add_to_whitelist=1'>Add</a>"
	usr << browse(dat, "window=whitelist;size=350x600")

/client/Topic(href, href_list, hsrc)
	if (href_list["add_to_whitelist"])
		if(!src.authenticated || !src.holder)	return
		var/new_ckey = input(src, "Type in a valid ckey.", "Add to Whitelist",null) as null|text
		if(new_ckey)
			message_admins("[key_name_admin(src)] added \"<I>[new_ckey]</I>\" to the whitelist.")
			whitelisted_ckeys += new_ckey
			src.whitelist()
	else if (href_list["remove_whitelist"])
		if(!src.authenticated || !src.holder)	return
		if(href_list["remove_whitelist"] in whitelisted_ckeys)
			message_admins("[key_name_admin(src)] removed \"<I>[href_list["remove_whitelist"]]</I>\" from the whitelist.")
			whitelisted_ckeys -= href_list["remove_whitelist"]
		else	src << "<I>Something went wrong!</I>"
		src.whitelist()
	else if (href_list["_src_"])
		if (!src.holder)
			message_admins("[usr.key] ([usr.client.address]) tried to use the admin panel without authorization.")
			log_admin("[key_name(usr)] tried to use the admin panel without authorization.")
			return
		switch(href_list["_src_"])
			if("holder")	hsrc = holder
			if("usr")		hsrc = mob
			if("vars")		return view_var_Topic(href,href_list,hsrc)
	else	..()
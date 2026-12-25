var/list/visits	 = list()
var/list/bums	 = list()
var/list/hobos	 = list()
var/list/juniors = list()
var/list/contrib = list()
var/list/eiserne = list()
var/list/masters = list()
var/list/lord_jb = list()

/mob/verb/adminhelp()
	set category = "Commands"
	set name = "Adminhelp"

	if (usr.muted)	return

	var/msg = input(usr,"Forward your complaints, queries, pleas and doubts to the abyss.","Adminhelp", null) as null|message
	msg = copytext(sanitize(trim(msg)), 1, MAX_MESSAGE_LEN)

	if(msg)
		for (var/mob/M in world)
			if (M.client && M.client.holder)
				M << "[SBLU]<b>[SRED]HELP:[_S] [key_name(src, M)](<A HREF='?src=\ref[M.client.holder];adminplayeropts=\ref[src]'>X</A>):</b> \
				[msg][_S]"

		usr << "[SBLU]<I>Your</I>[_S] <B>plea</B> [SBLU]<I>has been sent.</I>[_S]"
		log_admin("HELP: [key_name(src)]: [msg]")

/mob/verb/ooc(msg as text)
	set name = "OOC"

	if (config.enable_authentication && !usr.client.authorize() && !usr.client.authenticated)	return
	msg = copytext(sanitize(msg), 1, MAX_MESSAGE_LEN)
	if(!msg)													return
	else if (!src.client.listen_ooc)							return
	else if (!ooc_allowed && !src.client.holder)				return
	else if (src.muted)											return
	else if (findtext(msg, "byond://") && !src.client.holder)
		src << "<B>Advertising other servers is not allowed.</B>"
		log_admin("[key_name(src)] has attempted to advertise in OOC.")
		message_admins("[key_name_admin(src)] has attempted to advertise in OOC.")
		return

	log_ooc("[src.name]/[src.key] : [msg]")

	var/usedkey = (client && client.stealth) ? client.fakekey : key
	var/ooc_color = "ooc"
	if(usedkey)
		if (usedkey in lord_jb)			ooc_color = "lord_jb"
		else if (usedkey in eiserne)	ooc_color = "eiserne"
		else if (usedkey in contrib)	ooc_color = "contrib"
		else if (usedkey in juniors)	ooc_color = "junior"
		else if (usedkey in hobos)		ooc_color = "hobo"
		else if (usedkey in bums)		ooc_color = "bum"

	for (var/client/C)
		if(istype(C.mob, /mob/new_player))	C.mob << 'sound/jbsounds/ooc.ogg'
		if (src.client.holder && (!src.client.stealth || C.holder))
			C << "<span class='adminooc'><B>OOC: [src.key][src.client.stealth ? "/([src.client.fakekey])" : ""]: [msg]</B></span>"
		else if (C.listen_ooc)
			C << "<span class='[ooc_color]'><B>OOC: [src.client.stealth ? src.client.fakekey : src.key]: [msg]</B></span>"

/mob/verb/who()
	set name = "Who"

	var/list/peeps = list()

	for (var/mob/M in world)
		if (!M.client)	continue

		var/temp = ""
		var/usedkey = (M.client.stealth) ? M.client.fakekey : M.client.key
		var/col = "CLASS='7' COLOR=#A0A0BE"
		temp += (M.client.stealth && !usr.client.holder) ? "\t[M.client.fakekey]" : "\t[M.client][M.client.stealth ? " <i>(as [M.client.fakekey])</i>" : ""]"

		if		(usedkey in masters)	col = "CLASS='1' COLOR=#FFFFFF"
		else if (usedkey in eiserne)	col = "CLASS='2' COLOR=#293B96"
		else if (usedkey in contrib)	col = "CLASS='3' COLOR=#13790D"
		else if (usedkey in juniors)	col = "CLASS='4' COLOR=#800000"
		else if (usedkey in hobos)		col = "CLASS='5' COLOR=#FF0004"
		else if (usedkey in bums)		col = "CLASS='6' COLOR=#FF00BB"
		else if (usedkey in lord_jb)	col = "CLASS='7' COLOR=#FF6600"
		temp = "<FONT [col]>[temp]</FONT>"

		peeps += temp

	usr << "<b>Current Players ([length(peeps)]):</b>"
	for (var/p in sortList(peeps))	usr << p
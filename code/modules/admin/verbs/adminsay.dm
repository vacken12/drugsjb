/client/proc/cmd_admin_say(msg as text)
	set category = "Special Verbs"
	set name = "asay"
	set hidden = 1

	if (!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	if (!src.mob || src.mob.muted)
		return

	msg = copytext(sanitize(msg), 1, MAX_MESSAGE_LEN)
	log_admin("[key_name(src)] : [msg]")


	if (!msg)
		return

	for (var/mob/M in world)
		if (M.client && M.client.holder)	M << "<span class=\"admin\"><B>ADMIN:</B> [key_name(usr, M)]: [msg]</span>"
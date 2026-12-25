/client/proc/Jump(var/area/A in world)
	set desc = "Area to jump to"
	set category = "Special Verbs"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	usr.loc = pick(get_area_turfs(A))

	log_admin("[key_name(usr)] jumped to [A]")
	message_admins("[key_name_admin(usr)] jumped to [A]", 1)


/client/proc/jumptoturf(var/turf/T in world)
	set category = "Special Verbs"
	set name = "Jump to Turf"

	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return
	log_admin("[key_name(usr)] jumped to [T.x],[T.y],[T.z] in [T.loc]")
	message_admins("[key_name_admin(usr)] jumped to [T.x],[T.y],[T.z] in [T.loc]", 1)
	usr.loc = T
	return

/client/proc/jumptomob(var/mob/M in world)
	set category = "Special Verbs"
	set name = "Jump to Mob"

	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	log_admin("[key_name(usr)] jumped to [key_name(M)]")
	message_admins("[key_name_admin(usr)] jumped to [key_name_admin(M)]", 1)
	usr.loc = get_turf(M)

/client/proc/Getmob(var/mob/M in world)
	set category = "Special Verbs"
	set name = "Get Mob"
	set desc = "Mob to teleport"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	log_admin("[key_name(usr)] teleported [key_name(M)]")
	message_admins("[key_name_admin(usr)] teleported [key_name_admin(M)]", 1)
	if(M.buckled)
		M.buckled.buckled = null
		M.buckled = null
	M.loc = get_turf(usr)
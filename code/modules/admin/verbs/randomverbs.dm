/client/proc/cmd_admin_drop_everything(mob/M as mob in world)
	set category = null
	set name = "Drop Everything"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return
	for(var/obj/item/W in M)
		if (istype(W,/obj/item))
			M.u_equip(W)
			if (M.client)
				M.client.screen -= W
			if (W)
				W.loc = M.loc
				W.dropped(M)
				if(W)	W.layer = initial(W.layer)

	log_admin("[key_name(usr)] made [key_name(M)] drop everything!")
	message_admins("[key_name_admin(usr)] made [key_name_admin(M)] drop everything!", 1)

/client/proc/cmd_admin_subtle_message(mob/M as mob in world)
	set category = "Special Verbs"
	set name = "Subtle Message"

	if (!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	var/msg = input("Message:", "Subtle PM to [M.key]") as text

	if (!msg)
		return
	if (usr.client && usr.client.holder)
		M << "<B>You hear a voice in your head... <I>[msg]</I></B>"

	log_admin("SubtlePM: [key_name(usr)] -> [key_name(M)] : [msg]")
	message_admins("[SBLU]<B>SubtleMessage: [key_name_admin(usr)] -> [key_name_admin(M)] : [msg]</B>[_S]", 1)

/client/proc/cmd_admin_pm(mob/M as mob in world)
	set category = "Special Verbs"
	set name = "Admin PM"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return
	if(M)
		if(src.mob.muted)
			src << "You are muted have a nice day"
			return
		if (!( ismob(M) ))
			return
		var/t = input("Message:", "Private message to [M.key]")  as text
		if(src.holder.rank != "Host")
			t = strip_html(t,500)
		if (!( t ))
			return
		if (usr.client && usr.client.holder)
			M << "[SRED]Admin PM from-<b>[key_name(usr, M, 0)]</b>: [t][_S]"
			usr << "[SBLU]Admin PM to-<b>[key_name(M, usr, 1)]</b>: [t][_S]"
		else
			if (M.client && M.client.holder)
				M << "[SBLU]Reply PM from-<b>[key_name(usr, M, 1)]</b>: [t][_S]"
			else
				M << "[SRED]Reply PM from-<b>[key_name(usr, M, 0)]</b>: [t][_S]"
			usr << "[SBLU]Reply PM to-<b>[key_name(M, usr, 0)]</b>: [t][_S]"

		log_admin("PM: [key_name(usr)]->[key_name(M)] : [t]")

		for(var/mob/K in world)
			if(K && K.client && K.client.holder && K.key != usr.key && K.key != M.key)
				K << "<B><font color='blue'>PM: [key_name(usr, K)]-&gt;[key_name(M, K)]:</B> [SBLU][t][_S]</font>"

/client/proc/cmd_admin_mute(mob/M as mob in world)
	set category = null
	set name = "Toggle Mute"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return
	if (M.client && M.client.holder && (M.client.holder.level >= src.holder.level))
		alert("You cannot perform this action. You must be of a higher administrative rank!", null, null, null, null, null)
		return
	M.muted = !M.muted

	log_admin("[key_name(src)] has [(M.muted ? "muted" : "voiced")] [key_name(M)].")
	message_admins("[key_name_admin(src)] has [(M.muted ? "muted" : "voiced")] [key_name_admin(M)].", 1)

	M << "You have been [(M.muted ? "muted" : "voiced")]."

/client/proc/cmd_admin_rejuvenate(mob/M as mob in world)
	set category = "Special Verbs"
	set name = "Rejuvenate"
	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return
	if(!src.mob)	return
	if(isghost(M))
		alert("Cannot revive a ghost")
		return

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		for(var/A in H.organs)
			var/datum/organ/external/affecting = null
			if(!H.organs[A])    continue
			affecting = H.organs[A]
			if(!istype(affecting, /datum/organ/external))    continue
			affecting.heal_damage(1000, 1000)
		H.UpdateDamageIcon()
	M.fireloss = 0
	M.toxloss = 0
	M.bruteloss = 0
	M.oxyloss = 0
	M.paralysis = 0
	M.stunned = 0
	M.weakened = 0
	M.health = 100
	M.updatehealth()
	M.buckled = initial(M.buckled)
	M.handcuffed = initial(M.handcuffed)
	if (M.stat > 1)	M.stat=0

	M.visible_message("[SSEX][chaticon(M)] stands up, [his(M)] wounds fading away![_S]")

	log_admin("[key_name(usr)] healed / revived [key_name(M)]")
	message_admins("[SRED]Admin [key_name_admin(usr)] healed / revived [key_name_admin(M)]![_S]", 1)

/client/proc/cmd_admin_delete(atom/O as obj|mob|turf in world)
	set category = "Debug"
	set name = "Delete"

	if (!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	if (alert(src, "Are you sure you want to delete:\n[O]\nat ([O.x], [O.y], [O.z])?", "Confirmation", "Yes", "No") == "Yes")
		log_admin("[key_name(usr)] deleted [O] at ([O.x],[O.y],[O.z])")
		message_admins("[key_name_admin(usr)] deleted [O] at ([O.x],[O.y],[O.z])", 1)
		del(O)

/client/proc/cmd_admin_gib(mob/M as mob in world)
	set category = "Special Verbs"
	set name = "Gib"

	if (!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	if(usr.key != M.key && M.client)
		log_admin("[key_name(usr)] has gibbed [key_name(M)]")
		message_admins("[key_name_admin(usr)] has gibbed [key_name_admin(M)]", 1)

	if (isghost(M))	return

	M.gib()

/client/proc/toggle_view_range()
	set category = "Special Verbs"
	set name = "Toggle View Range"
	set desc = "switches between 1x and custom views"

	if(src.view == world.view)
		src.view = input("Select view range:", "View Range", 7) in list(1,2,3,4,5,6,7,8,9,10,11,12,13,14)
	else
		src.view = world.view
/obj/gibber
	name = "meat grinder"
	desc = "The name isn't descriptive enough?"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "grinder"
	density = 1
	anchored = 1
	filters = filter(type="drop_shadow", size=1, x=0)
	var/operating = 0
	var/dirty = 0
	var/gibtime = 40
	var/mob/occupant
	var/hacked = 0.0

/obj/gibber/relaymove(mob/user as mob)
	src.go_out()
	return

/obj/gibber/attack_hand(mob/user as mob)
	if(operating)
		user << "[SRED]It's locked and running.[_S]"
		return
	else if(!src.hacked && ishuman(user) && istype(user:wear_suit, /obj/item/clothing/suit/teksuit))
		user << "[SRED]<B><I>You engage the auto-cleaning mechanism in [chaticon(src)] with your TEK-suit.</I></B>[_S]"
		src.hacked = 1.0
	else
		src.startgibbing(user)

/obj/gibber/attackby(obj/item/weapon/grab/G as obj, mob/user as mob)
	if(!isgrab(G))	return
	if(src.occupant)
		user << "[SRED][chaticon(src)] is full, empty it first![_S]"
		return
	if (!( isgrab(G)) || !(ishuman(G.affecting)))
		user << "[SRED]This is not suitable for [chaticon(src)]![_S]"
		return

	user.visible_message("[SRED][chaticon(user)] starts to put [chaticon(G.affecting)] into [chaticon(src)]![_S]")
	if(!do_after(user, 100))	return
	if(G.affecting)
		user.visible_message("[SRED][chaticon(user)] stuffs [chaticon(G.affecting)] into [chaticon(src)]![_S]")
		var/mob/M = G.affecting
		if(M.client)
			M.client.perspective = EYE_PERSPECTIVE
			M.client.eye = src
		M.loc = src
		src.occupant = M
		del(G)

/obj/gibber/verb/eject()
	set src in oview(1)

	if (usr.stat != 0)
		return
	src.go_out()
	return

/obj/gibber/proc/go_out()
	if (!src.occupant)
		return
	for(var/obj/O in src)
		O.loc = src.loc
	if (src.occupant.client)
		src.occupant.client.eye = src.occupant.client.mob
		src.occupant.client.perspective = MOB_PERSPECTIVE
	src.occupant.loc = src.loc
	src.occupant = null
	return


/obj/gibber/proc/startgibbing(mob/user as mob)
	if(dirty)
		user << "[SRED][chaticon(src)] is jammed with bone fragments and sinews.[_S]"
		return
	if(src.operating || !src.occupant)	return
	else
		var/occupant_name = (src.occupant.real_name) ? src.occupant.real_name : src.occupant.name
		src.visible_message("[SRED]<B>[chaticon(src)] starts grinding up its contents.</B>[_S]")
		src.operating = 1


		if(!(occupant.mind && occupant.mind.special_role == "Parasite"))	src.dirty++
		if(src.hacked)														src.dirty = 0.0

		if(src.occupant.client)
			var/mob/dead/observer/newmob
			newmob = new/mob/dead/observer(src.occupant)
			src.occupant:client:mob = newmob
			newmob:client:eye = newmob
		del(src.occupant)

		playsound(src.loc, 'sound/jbsounds/meatgrinder.ogg', 80)
		for(var/i=0,i<src.gibtime,i++)
			set_pix_x_y( rand(-3,3), rand(0,1) )
			sleep(1)
		playsound(src.loc, 'sound/jbsounds/blood_dmg.ogg', 75, 1)
		set_pix_x_y(0, 0)
		operating = 0
		for(var/turf/T in oview(3,src))
			if(!T.density && prob(80))
				if(prob(45) && !T.contents.len)	new /obj/decal/cleanable/blood/gibs(T)
				var/obj/item/M = new/obj/item/weapon/rc/food/snacks/humanmeat(T)
				M.name = occupant_name + " meat"
		if(src.dirty)	src.icon_state = "grinderbloody"
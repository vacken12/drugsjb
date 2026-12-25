/obj/machinery/name = "machinery"

/obj/machinery/New()
	..()
	if(istype(src,/obj/machinery/door/unpowered) || istype(src,/obj/machinery/nuke))	return
	machines.Add(src)

/obj/machinery/Del()
	machines.Remove(src)
	..()

/obj/machinery/proc/process()
	return

/obj/machinery/Topic(href, href_list)
	..()
	if(usr.restrained() || usr.lying || usr.stat)			return 1
	if ((!in_range(src, usr) || !istype(src.loc, /turf)))	return 1
	return 0

/obj/machinery/attack_hand(mob/user as mob)
	if(user.lying || user.stat)	return 1
	if ((get_dist(src, user) > 1 || !istype(src.loc, /turf)))	return 1
	return 0
/atom
	layer = 2
	var/level = 2
	var/flags = FPRINT
	var/fingerprints = null
	var/list/fingerprintshidden = new/list()
	var/fingerprintslast = null
	var/blood_DNA = null
	var/last_bumped = 0
	var/datum/reagents/reagents = null


	proc/is_open_container()
		return flags & OPENCONTAINER

/atom/proc/CheckExit()
	return 1

/atom/proc/HasEntered(atom/movable/AM as mob|obj)
	return

/atom/movable/overlay/attackby(a, b)
	if (src.master)	return src.master.attackby(a, b)
	return

/atom/movable/overlay/attack_hand(a, b, c)
	if (src.master)	return src.master.attack_hand(a, b, c)
	return

/atom/movable/overlay/New()
	for(var/x in src.verbs)
		src.verbs -= x
	return


/atom/movable
	layer = 3
	var/anchored = 0
	var/l_move_time = 1
	var/throwing = 0
	var/throw_speed = 2
	var/throw_range = 7

/atom/movable/overlay
	var/atom/master = null
	anchored = 1

/atom/movable/Move()
	. = ..()
	src.l_move_time = world.timeofday
	if(istype(src, /obj/item) && !(locate(/obj/table) in src.loc) && src.layer == 4.1)	src.layer = 3
	return
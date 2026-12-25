/obj/stool
	name = "stool"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "stool"
	flags = FPRINT
	var/mob/buckled = null

/obj/stool/bed
	name = "bed"
	icon_state = "bed"
	anchored = 1.0
	filters = filter(type="drop_shadow", size=1, x=0)

/obj/stool/bed/Del()
	if (ismob(src.buckled))
		src.buckled.lying = 0
		src.buckled.anchored = 0
		src.buckled.buckled = null
	..()
	return

/obj/stool/bed/MouseDrop_T(mob/M as mob, mob/user as mob)
	if (!ticker || !ismob(M) || get_dist(src, user) > 1 || M.loc != src.loc || user.restrained() || usr.stat || src.buckled)	return

	if (M == usr)						user.visible_message("[SBLU][chaticon(user)] lays down on [chaticon(src)].[_S]")
	else if(user.a_intent == "help")	user.visible_message("[SGRN][chaticon(user)] sets [chaticon(M)] down on [chaticon(src)].[_S]")
	else								user.visible_message("[SRED][chaticon(user)] pushes [chaticon(M)] down on [chaticon(src)].[_S]")

	M.lying = 1
	M.anchored = 1
	M.loc = src.loc
	M.buckled = src
	src.buckled = M

	return

/obj/stool/bed/attack_hand(mob/user as mob)
	if (src.buckled)
		if (src.buckled == usr)
			user.visible_message("[SGRN][chaticon(user)] gets up from [chaticon(src)].[_S]")
		else
			if(user.a_intent == "help")
				user.visible_message("[SGRN][chaticon(user)] helps [chaticon(src.buckled)] sit up on [chaticon(src)].[_S]")
			else
				user.visible_message("[SRED][chaticon(user)] aggressively pulls [chaticon(src.buckled)] up from [chaticon(src)].[_S]")
		src.buckled.anchored = 0
		src.buckled.buckled = null
		src.buckled = null
	return

//CHAIR//
//CHAIR//
//CHAIR//
/obj/stool/chair
	name = "chair"
	desc = "Sturdy and thermite-free. Great for bashing."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "wheel_chair"
	anchored = 1.0

/obj/stool/chair/New()
	src.verbs -= /atom/movable/verb/pull
	if (src.dir == NORTH)	src.layer = FLY_LAYER
	return

/obj/stool/chair/Del()
	if (ismob(src.buckled))	src.buckled = null
	..()
	return

/obj/stool/chair/MouseDrop_T(mob/M as mob, mob/user as mob)
	if (!ticker || !ismob(M) || get_dist(src, user) > 1 || user.restrained() || usr.lying || usr.stat || src.buckled)	return

	if (M == usr)
		user.visible_message("[SBLU][chaticon(user)] sits on [chaticon(src)].[_S]")
		user.change_dir(dir)
	else
		if(user.a_intent == "help")
			user.visible_message("[SGRN][chaticon(user)] helps [chaticon(M)] sit down on [chaticon(src)].[_S]")
		else
			user.visible_message("[SRED][chaticon(user)] aggressively sets [chaticon(M)] down on [chaticon(src)].[_S]")

	M.anchored = 1
	M.buckled = src
	M.loc = src.loc
	src.buckled = M
	return

/obj/stool/chair/attack_hand(mob/user as mob)
	if (src.buckled)
		if (src.buckled == usr)
			user.visible_message("[SGRN][chaticon(user)] gets up from [chaticon(src)].[_S]")
		else
			if(user.a_intent == "help")
				user.visible_message("[SGRN][chaticon(user)] helps [chaticon(src.buckled)] get up from [chaticon(src)].[_S]")
			else
				user.visible_message("[SRED][chaticon(user)] aggressively removes [chaticon(src.buckled)] from [chaticon(src)].[_S]")
		src.buckled.anchored = 0
		src.buckled.buckled = null
		src.buckled = null
	return

/obj/stool/chair/bench
	name = "bench"
	icon_state = "benchL"
	desc = "Perfect for catching your breath."

/obj/stool/chair/classroom
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "chair"
	dir = EAST

/obj/stool/chair/classroom/proc/rot(n as num)
	if(isnum(n))	src.dir = n
	src.layer = (src.dir == NORTH ? MOB_LAYER+0.5 : OBJ_LAYER)

	for(var/obj/container/classdesk/CD in src.loc)	if(CD.dir != dir)	CD.rot(dir)

	for(var/mob/living/carbon/human/H in src.loc)	H.change_dir(dir)
	return

/obj/stool/chair/classroom/verb/Rotate_CW()
	set name = "Rotate (CW)"
	set src in oview(1)

	if(ishuman(usr) && !usr.stat && !usr.lying && !usr.stunned && usr.client && in_range(src, usr))	return rot(turn(src.dir, -90))

/obj/stool/chair/classroom/verb/Rotate_CCW()
	set name = "Rotate (CCW)"
	set src in oview(1)

	if(ishuman(usr) && !usr.stat && !usr.lying && !usr.stunned && usr.client && in_range(src, usr))	return rot(turn(src.dir, 90))

/obj/stool/chair/classroom/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover, /obj/beam) || mover.flags & 2)	return 1
	if(air_group || (height==0))					return 1
	if(get_dir(loc, target) == turn(src.dir, 180))	return 0
	else return 1

/obj/stool/chair/classroom/CheckExit(atom/movable/O as mob|obj, target as turf)
	if(istype(O, /obj/beam) || O.flags & 2)			return 1
	if(get_dir(O.loc, target) == turn(dir, 180))	return 0
	return 1

/obj/stool/chair/classroom/MouseDrop(atom/over_object)
	if (ishuman(over_object))

		if(src.buckled)
			over_object << "[SMAG]Someone is sitting on that chair![_S]"
			return

		var/mob/living/carbon/human/H = over_object
		if (!H.restrained() && !H.stat && !H.lying  && in_range(src, over_object))
			if(H.equipped() || H.other_equipped() || !H.organs["l_hand"] || !H.organs["r_hand"])
				H << "[SMAG]I will need both hands for this.[_S]"
				return
			var/obj/item/weapon/twohanded/chair/C = new/obj/item/weapon/twohanded/chair(src.loc)
			C.origin = src
			src.loc = C
			C.attack_hand(H)
			H.visible_message("[SRED][chaticon(H)] grabs [chaticon(src)]![_S]","[SGRN]You grab [chaticon(src)][_S].")

/obj/item/weapon/twohanded/chair
	name = "chair"
	desc = "Sturdy and thermite-free. Great for bashing."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "chairitem"
	attack_type = "BLUNT"
	var/obj/stool/chair/classroom/origin
	hitsound = list('sound/jbsounds/blunt1.ogg','sound/jbsounds/blunt2.ogg','sound/jbsounds/blunt3.ogg')
	dropsound = list('sound/jbsounds/drop_wood.ogg')

	w_class = 4.0
	throwforce = 16
	force = 7.0
	force_unwielded = 7.0
	force_wielded   = 7.0

/obj/item/weapon/twohanded/chair/attack_hand(mob/user as mob)
	if(user.equipped() || user.other_equipped() || !user.organs["l_hand"] || !user.organs["r_hand"])
		user << "[SMAG]I will need both hands for this.[_S]"
		return
	..()
	return

/obj/item/weapon/twohanded/chair/pickup(mob/user)
	src.attack_self(user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		src.throw_range = 0 + ceil(H.get_stat("POW")/3)

/obj/item/weapon/twohanded/chair/attack_self(mob/user as mob)
	if(wielded && origin && isturf(user.loc))
		origin.loc = user.loc
		origin.loc.Entered(origin, src)
		origin.dir = user.dir
		origin.rot()
		user.visible_message("[SGRN][chaticon(user)] sets down [chaticon(origin)] on the floor.[_S]",\
		"[SBLU]You set down [chaticon(origin)] on the floor.[_S]")
		user.drop_from_slot(src)
		del(src)
		return
	..()

/obj/item/weapon/twohanded/chair/throw_impact(atom/hit_atom)
	..()
	if(ishuman(hit_atom) && isturf(loc))
		var/mob/living/carbon/human/H = hit_atom
		H.Weaken(rand(4,8))
		H.visible_message("[SRED]<I>[chaticon(H)] falls to the floor!</I>[_S]")
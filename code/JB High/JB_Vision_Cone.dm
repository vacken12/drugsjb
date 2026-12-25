#define OPPOSITE_DIR(D) turn(D, 180)
/mob
	var/list/hidden_mobs = list()
	var/obj/screen/fov

/mob/living/var/list/in_vision_cones = list()

/client/var/list/hidden_atoms = list()

/obj/screen/fov
	icon = 'icons/mob/hide.dmi'
	icon_state = "combat"
	name = " "
	screen_loc = "1,1"
	mouse_opacity = 0
	layer = 14

/mob/proc/InCone(atom/center = usr, dir = NORTH)
	if(get_dist(center, src) == 0 || src == center) return 0
	var/d = get_dir(center, src)
	if(!d || d == dir)			return 1
	if(dir & (dir-1))			return (d & ~dir) ? 0 : 1
	if(!(d & dir))				return 0
	var/dx = abs(x - center.x)
	var/dy = abs(y - center.y)
	if(dx == dy)				return 1
	if(dy > dx)					return (dir & (NORTH|SOUTH)) ? 1 : 0
	return (dir & (EAST|WEST)) ? 1 : 0

/mob/dead/InCone(mob/center = usr, dir = NORTH)
	return

/mob/living/InCone(mob/center = usr, dir = NORTH)
	. = ..()
	for(var/obj/item/weapon/grab/G in center)
		if(src == G.affecting)	return 0
		else					return .

proc/cone(atom/center = usr, dir = NORTH, list/list = oview(center))
	for(var/turf/T in list)	for(var/mob/M in T.contents)	if(!M.InCone(center, dir)) list -= M
	return list

/mob/proc/update_vision_cone()
	return

/mob/living/carbon/human/update_vision_cone()
	if(lying)	src.dir = SOUTH
	var/delay = 10
	var/image/I = null
	for(I in src?.client?.hidden_atoms)
		I.override = 0
		spawn(delay)	del(I)
		delay += 10
	src.check_fov()
	src.hidden_mobs = list()
	src?.client?.hidden_atoms = list()
	if(client)
		src.fov.dir = src.dir
		if(istype(src.glasses,/obj/item/clothing/glasses/eyepatch))	src.fov.icon_state = "right_eye"
		else	src.fov.icon_state = initial(src.fov.icon_state)
	if(client && fov.alpha || !client && !resting || !client && !lying)
		var/mob/living/carbon/human/M
		var/direction = src.dir
		for(M in cone(src, OPPOSITE_DIR(direction), view(8, src)))
			I = image("split", M)
			I.override = 1
			src?.client?.images += I
			src?.client?.hidden_atoms += I
			src.hidden_mobs += M
			M.in_vision_cones[src.client] = 1
			if(src.pulling == M)	I.override = 0

			for(var/obj/X in M.vis_contents)
				var/image/I2 = image("split", X)
				src?.client?.images += I2
				src?.client?.hidden_atoms += I2
				I2.override = I.override
	else
		return

	if(src.client)
		for(var/image/X in src.client.images)
			if(ishuman(X.loc))
				X.alpha = (X.loc in src.hidden_mobs) ? 0 : 255
				if(X.name == "hate" && X.loc.name == "Kumakuro")	X.alpha = 0
			else if(istype(X.loc, /obj/maptexttest) && X.name != "unremovable")
				X.alpha = ((X.loc.loc in src.hidden_mobs)) ? 0 : 255

/mob/living/carbon/human/proc/SetFov(var/n)
	if(!n)	hide_cone()
	else	show_cone()

/mob/living/carbon/human/proc/check_fov()
	if(resting || lying || (mutations & 32) || istype(src.glasses,/obj/item/clothing/glasses/truesight) || \
		(src.client && src.client.eye != src) )	hide_cone()
	else	show_cone()

/mob/living/carbon/human/proc/show_cone()
	if(src.fov)	src.fov.alpha = 255
/mob/living/carbon/human/proc/hide_cone()
	if(src.fov)	src.fov.alpha = 0
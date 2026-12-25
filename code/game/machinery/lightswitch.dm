// the light switch
// can have multiple per area
// can also operate on non-loc area through "otherarea" var

/obj/light_switch
	name = null
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "light1"
	anchored = 1.0
	filters = filter(type="drop_shadow", size=1, x=0)
	var/on = 0			// FOR JB HIGH : leave at 0
	var/area/area = null
	var/otherarea = null

/obj/light_switch/New()
	..()
	spawn(5)
		src.area = src.loc.loc

		if(otherarea)
			src.area = locate(text2path("/area/[otherarea]"))

		if(!name)
			name = "light switch ([area.name])"

		src.attack_hand()
		updateicon()


/obj/light_switch/proc/updateicon()
	icon_state = "light[on ? "1" : "0"]"

/obj/light_switch/examine()
	if(..())
		usr << "<I>It's turned [on ? "on" : "off"].</I>"
		if(isturf(src.loc))	new/obj/maptexttest("It's turned o[on ? "n" : "ff"].", src, 1, can_hear=list(usr))
		return 1

/obj/light_switch/attackby(obj/item/weapon/W as obj, mob/user as mob)
	return attack_hand(user)

/obj/light_switch/attack_hand(mob/user)
	if(user && ismob(user))	user.approach_animation(src)
	on = !on
	playsound(loc, (on ? 'sound/jbsounds/lightswitch_on.ogg' : 'sound/jbsounds/lightswitch_off.ogg') , rand(50,80))

	for(var/area/A in area.master.related)
		A.lightswitch = on

		for(var/obj/light_switch/L in A)
			L.on = on
			L.updateicon()

	for(var/area/RA in area.master.related)
		for(var/obj/light/M in RA)
			if(istype(M,/obj/light/lamp))	continue
			var/area/A = src.loc.loc
			A = A.master
			M.seton(A.lightswitch)
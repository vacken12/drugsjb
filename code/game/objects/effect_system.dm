/obj/effects
	name = "effects"
	icon = 'icons/effects/effects.dmi'
	mouse_opacity = 0
	flags = TABLEPASS

/obj/effects/water
	name = "water"
	icon = 'icons/effects/effects.dmi'
	icon_state = "extinguish"
	var/life = 15.0
	flags = 2.0
	mouse_opacity = 0

/obj/effects/water/New()
	..()
	spawn( 70 )
		del(src)
		return
	return

/obj/effects/water/Move(turf/newloc)
	if (--src.life < 1)	del(src)
	if(newloc.density)	return 0
	.=..()


/////////////////////////////////////////////


/obj/effects/steam
	name = "steam"
	icon = 'icons/effects/effects.dmi'
	icon_state = "extinguish"
	density = 0

/datum/effects/system/steam_spread
	var/number = 3
	var/cardinals = 0
	var/turf/location
	var/atom/holder

/datum/effects/system/steam_spread/proc/set_up(n = 3, c = 0, turf/loc)
	if(n > 10)
		n = 10
	number = n
	cardinals = c
	location = loc

/datum/effects/system/steam_spread/proc/attach(atom/atom)
	holder = atom

/datum/effects/system/steam_spread/proc/start()
	var/i = 0
	for(i=0, i<src.number, i++)
		spawn(0)
			if(holder)
				src.location = get_turf(holder)
			var/obj/effects/steam/steam = new /obj/effects/steam(src.location)
			var/direction
			if(src.cardinals)
				direction = pick(cardinal)
			else
				direction = pick(alldirs)
			for(i=0, i<pick(1,2,3), i++)
				sleep(5)
				step(steam,direction)
			spawn(20)
				del(steam)


/////////////////////////////////////////////


/obj/effects/sparks
	name = "sparks"
	icon_state = "sparks"
	var/amount = 6.0
	anchored = 1.0
	mouse_opacity = 0

/obj/effects/sparks/New()
	..()
	playsound(src.loc, "sparks", 100, 1)
	spawn (100)	del(src)
	return

/datum/effects/system/spark_spread
	var/number = 3
	var/cardinals = 0
	var/turf/location
	var/atom/holder
	var/total_sparks = 0

/datum/effects/system/spark_spread/proc/set_up(n = 3, c = 0, loca)
	if(n > 10)
		n = 10
	number = n
	cardinals = c
	if(istype(loca, /turf/))
		location = loca
	else
		location = get_turf(loca)

/datum/effects/system/spark_spread/proc/attach(atom/atom)
	holder = atom

/datum/effects/system/spark_spread/proc/start()
	var/i = 0
	for(i=0, i<src.number, i++)
		if(src.total_sparks > 20)
			return
		spawn(0)
			if(holder)
				src.location = get_turf(holder)
			var/obj/effects/sparks/sparks = new /obj/effects/sparks(src.location)
			src.total_sparks++
			var/direction
			if(src.cardinals)
				direction = pick(cardinal)
			else
				direction = pick(alldirs)
			for(i=0, i<pick(1,2,3), i++)
				sleep(5)
				step(sparks,direction)
			spawn(20)
				del(sparks)
				src.total_sparks--


/////////////////////////////////////////////


/obj/effects/harmless_smoke
	name = "smoke"
	icon_state = "smoke"
	opacity = 1
	anchored = 0.0
	mouse_opacity = 0
	var/amount = 6.0
	icon = 'icons/effects/96x96.dmi'
	pixel_x = -32
	pixel_y = -32

/obj/effects/harmless_smoke/New()
	..()
	var/timer = 100

	if(istype(src,/obj/effects/harmless_smoke/agent_orange))
		alpha = rand(90,180)
		timer = rand(560,700)
	else if(istype(src.loc.loc,/area/school/sauna))
		layer = 4.1
		opacity = 0
		alpha = rand(40,120)
		timer = rand(25,55)

	spawn (timer)	del(src)
	return

/obj/effects/harmless_smoke/Move()
	..()
	return

/datum/effects/system/harmless_smoke_spread
	var/number = 3
	var/cardinals = 0
	var/turf/location
	var/atom/holder
	var/total_smoke = 0
	var/direction

/datum/effects/system/harmless_smoke_spread/proc/set_up(n = 5, c = 0, loca, direct)
	if(n > 10)	n = 10
	number = n
	cardinals = c
	location = get_turf(loca)
	if(direct)	direction = direct

/datum/effects/system/harmless_smoke_spread/proc/attach(atom/atom)
	holder = atom

/datum/effects/system/harmless_smoke_spread/proc/start(var/nocive = 0)
	var/i = 0
	for(i=0, i<src.number, i++)
		if(src.total_smoke > 20)	return
		spawn(0)
			if(holder)	src.location = get_turf(holder)

			var/obj/effects/harmless_smoke/smoke = (nocive) ? new/obj/effects/harmless_smoke/agent_orange(src.location) : \
			new/obj/effects/harmless_smoke(src.location)

			src.total_smoke++
			var/direction = (src.direction) ? src.direction : ((src.cardinals) ? pick(cardinal) : pick(alldirs))

			for(i=0, i<pick(0,1,1,1,2,2,2,3), i++)
				sleep(3)
				step(smoke,direction)

			if(!nocive)
				spawn(75+rand(10,30))
					del(smoke)
					src.total_smoke--
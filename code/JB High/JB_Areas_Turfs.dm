/area
	level = null
	name = "Space"
	icon = 'icons/turf/areas.dmi'
	icon_state = "unknown"
	layer = 10
	mouse_opacity = 0
	var/lightswitch = 1
	var/lighting_use_dynamic = 1
	var/area/master
	var/list/related
	var/soundenv = SENV_LIVINGROOM
// ===

/area/start
	name = "start area"
	icon_state = "start"
	lighting_use_dynamic = 0
	soundenv = -2

/area/New()
	spawn(1)
		master = src
		related = list(src)
		src.icon = 'icons/effects/tile_effects.dmi'
		src.layer = 6.5

		if(name == "Space")	lighting_use_dynamic = 0

/*AREAS*/
/area/outside
	name = "Outside"
	icon_state = "outside"
	layer = 7
	soundenv = SENV_PARKING_LOT

/area/school
	name = "School"
	icon_state = "school"

/area/school/cellar
	name = "Cellar"
	icon_state = "cellar"
	soundenv = SENV_SEWER_PIPE

/area/school/floor1
	name = "1F"
	soundenv = SENV_ALLEY

/area/school/floor2
	name = "2F"
	soundenv = SENV_ALLEY

/*1ST FLOOR*/
/area/school/classroom/
	icon_state = "classroom"

	a/name = "Classroom A"
	b/name = "Classroom B"
	c/name = "Classroom C"
	d/name = "Classroom D"
	e/name = "Classroom E"
	f/name = "Classroom F"
	g/name = "Classroom G"
	h/name = "Classroom H"

/area/school/bathroom/
	name = "Bathroom"
	icon_state = "restrooms"
	soundenv = SENV_BATHROOM

	m/name = "Men's Restroom"
	f/name = "Ladies' Restroom"

/area/school/principal
	name = "Principal's Office"
	icon_state = "principal"

/area/school/teacher
	name = "Teacher's Lounge"
	icon_state = "teachers"

/area/school/nurse
	name = "Infirmary"
	icon_state = "infirmary"

/area/school/kitchen
	name = "Home Ec. Room"
	icon_state = "kitchen"

/area/school/gym
	name = "Gym"
	icon_state = "gym"
	soundenv = SENV_CONCERT_HALL

/area/school/gym_eq
	name = "Equipment Rooms"
	icon_state = "gym_storage"
	soundenv = SENV_DIZZY

/area/school/sauna
	name = "Sauna"
	icon_state = "sauna"
	var/obj/machinery/sauna/controller

/*2ND FLOOR*/

/area/school/lab
	name = "Laboratory"
	icon_state = "lab"

/area/school/freezer
	name = "Freezer"
	icon_state = "freezer"
	soundenv = SENV_HANGAR

/area/school/tearoom
	name = "Student Council Room"
	icon_state = "scr"
	soundenv = SENV_AUDITORIUM

/area/school/janitor
	name = "Utility Closet"
	icon_state = "janitor"
	soundenv = SENV_DIZZY

/area/school/library
	name = "Library"
	icon_state = "library"
	soundenv = SENV_AUDITORIUM

/area/school/computerlab
	name = "Language Lab"
	icon_state = "language_lab"

/*AREAS END*/


/*TURFS*/
/turf/unsimulated/floor/grass
	icon_state = "grass1"

/turf/unsimulated/floor/roof
	icon_state = "rooftop"

/turf/unsimulated/floor/cobblestone
	icon = 'icons/turf/JB1.dmi'
	icon_state = "cobblestone"

/turf/unsimulated/floor/grass/New()
	..()
	spawn(2)	if( prob(65) && !(locate(/obj/decal) in src) )	overlays += icon(icon, "autumn_leaves", pick(cardinal))

/turf/unsimulated/floor/roof/New()
	..()
	spawn(2)	if( prob(5) && !(locate(/obj/decal/flowers) in src) )	overlays += icon(icon, "autumn_leaves", pick(cardinal))


turf/unsimulated/floor/cellar
	icon_state = "AH_F9"

turf/unsimulated/floor/freezer
	icon_state = "freezerfloor"

turf/unsimulated/floor/school
	icon_state = "AH_F1"

turf/unsimulated/floor/pool
	icon_state = "pool"

turf/unsimulated/floor/pool/New()
	..()
	var/image/I = new/image(icon, src.loc, "pool2", 3.2)
	I.alpha = 200
	overlays += I

turf/unsimulated/floor/pool/Entered(AM as mob|obj, atom/OldLoc)
	..()
	if(istype(AM, /mob/ao_oni) || isnoise(AM)) return
	if(OldLoc && OldLoc.type != src.type)	playsound(src, 'sound/jbsounds/pool_enter.ogg', 65, 1)
	if(ismovable(AM) && !istype(AM,/atom/movable/lighting_overlay))	floating_atoms.Add(AM)
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		H.update_wet_overlay()
		H.update_clothing()

turf/unsimulated/floor/pool/Exited(atom/movable/Obj, atom/newloc)
	..()
	if(istype(Obj, /mob/ao_oni) || isnoise(Obj)) return
	if(newloc && newloc.type != src.type)	playsound(src, 'sound/jbsounds/pool_exit.ogg', 65, 1)
	if(ismovable(Obj))	floating_atoms.Remove(Obj)
	if(!istype(newloc, src.type) && ishuman(Obj))
		var/mob/living/carbon/human/H = Obj
		H.update_wet_overlay()
		H.update_clothing()

/mob/living/carbon/human/proc/update_wet_overlay()
	if(istype(src.loc,/turf/unsimulated/floor/pool))
		if(on_fire)	on_fire = 0.0
		if(!lying)
			var/icon/I = new/icon(stand_icon)
			for(var/A in overlays)	I.Blend(icon(A:icon,A:icon_state,dir),ICON_OVERLAY)
			I.Blend(new /icon('icons/effects/blood.dmi', "thisisfuckingstupid"),ICON_ADD)
			I.Blend(new /icon('icons/turf/floors.dmi', "pool2"),ICON_MULTIPLY)
			wet_overlay = image(I,layer=MOB_LAYER)
		else
			var/image/I = image("icon" = 'icons/turf/floors.dmi', "icon_state" = "pool3", "layer" = MOB_LAYER)
			if(src.loc.color)	I.color = src.loc.color
			wet_overlay = I
		wet_overlay.name = "wet_overlay"
		wet_overlay.alpha = 200
	else	wet_overlay = null

var/list/floating_atoms = list()

proc/float_animation(var/atom/A)
	if(A && ismovable(A))
		if(!istype(A.loc,/turf/unsimulated/floor/pool) ||  istype(A,/atom/movable/lighting_overlay))
			floating_atoms.Remove(A)
			A.pixel_y = 0
			return
		if(A.pixel_y == 0)
			var/max = 8
			for(var/i=1, i<=max, i++)
				spawn(i*2)
					if(A)
						A.pixel_y = (i <= floor(max/2)) ? A.pixel_y+1 : A.pixel_y-1
						if(i == max)	A.pixel_y = 0

/*LOBBY*/
/turf/unsimulated/wall/lobby
	name = "Lobby"
	icon = 'icons/misc/T1.jpg'
	layer = 90
	pixel_x = -224
	pixel_y = -224
	mouse_opacity = 0.0
	New()
		icon = pick('icons/misc/T1.jpg','icons/misc/T2.jpg','icons/misc/T3.jpg','icons/misc/T4.png','icons/misc/T5.jpg','icons/misc/T6.jpg',\
'icons/misc/T7.jpg','icons/misc/T8.jpg','icons/misc/T9.png')
		process()

	proc/process()
		if(prob(15))
			if(prob(85))
				color = pick("#C0C0C0","#FF0000","#960000","#800000","#640000","#960000","#FF0000")
				spawn(rand(1,3))	color = null
				if(prob(20))
					src.transform = turn(src.transform, 180)
					spawn(1)	transform = initial(transform)

			transform *= rand(103,109)/100
			set_pix_x_y(-224 + rand(-6,6), -224 + rand(-6,6))
			spawn(1)
				set_pix_x_y(-224, -224)
				spawn(1)
					set_pix_x_y(-224 + rand(-4,4), -224 +rand(-4,4))
					spawn(1)
						set_pix_x_y(-224, -224)
						transform = initial(transform)



		spawn(12)
			process()
			return

/obj/overlay/logotype
	name = ""
	icon = 'icons/misc/fullscreen.dmi'
	icon_state = "logotype"
	layer = 91
	pixel_x = -224
	pixel_y = -224
	maptext_width = 480
	mouse_opacity = 0.0
	New()
		for(var/obj/overlay/logotype/O in src.loc)	if(O != src)	del(O)

		var/list/lobby_quotes = dd_file2list("config/lobbyquotes.txt")
		if(lobby_quotes.len) maptext = "<div style=\"text-align: right; text-shadow: 2px 2px 3px red;\"><I>[pick(lobby_quotes)]</I></div>"

/obj/zlevelshow
	name = ""
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pencil_erase"
	appearance_flags = KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE
	layer = 2.1
	mouse_opacity = 0
	vis_flags = VIS_HIDE
	var/show_loc = "grass"

	groundfloordown
		show_loc = "z11"
		icon_state = "Padlock"

	groundfloorup
		show_loc = "z12"
		icon_state = "lockpick"

	pool
		show_loc = "pool"
		icon_state = "stool"

	windows
		show_loc = "wnds"
		icon_state = "Padlock&Key"

	windowss
		show_loc = "wnd2"
		icon_state = "PadlockKey"

	New()
		icon_state = null
		filters = null
		vis_contents = null
		var/turf/T = null
		switch(show_loc)
			if("grass")	T = locate(81,58,2)
			if("z11")	T = locate(x,y+1,z-1)
			if("z12")	T = locate(x,y+1,2)
			if("pool")	T = locate(x-6,y+8,2)
			if("wnds")	T = locate(x-1,y+2,2)
			if("wnd2")	T = locate(x,y+2,2)
			if("wndR")	T = locate(x,y+2,2)
			if("wnd3")	T = locate(x-1,y+3,2)
			if("wndR3")	T = locate(x,y+3,2)
		if(T)
			if(locate(/obj/window/decoration/rooffence) in src.loc)	src.layer = 4.09
			T.shown_by += src
			vis_contents += T
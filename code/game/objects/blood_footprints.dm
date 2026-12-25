#define TRACKS_COMING_NORTH 1
#define TRACKS_COMING_SOUTH 2
#define TRACKS_COMING_EAST  4
#define TRACKS_COMING_WEST  8
#define TRACKS_GOING_NORTH  16
#define TRACKS_GOING_SOUTH  32
#define TRACKS_GOING_EAST   64
#define TRACKS_GOING_WEST   128
#define TRACKS_CRUSTIFY_TIME   50

var/global/list/image/fluidtrack_cache=list()

/datum/fluidtrack
	var/direction=0
	var/basecolor="#A10808"
	var/wet=0
	var/fresh=1
	var/crusty=0
	var/image/overlay

	New(_direction,_color,_wet)
		src.direction=_direction
		src.basecolor=_color
		src.wet=_wet

/obj/decal/cleanable/blood/tracks
	random_icon_states = null
	var/dirs=0
	icon = null
	var/coming_state="blood1"
	var/going_state="blood2"
	var/updatedtracks=0

	var/list/setdirs=list(
		"1"=0,
		"2"=0,
		"4"=0,
		"8"=0,
		"16"=0,
		"32"=0,
		"64"=0,
		"128"=0
	)

	var/list/datum/fluidtrack/stack=list()

	proc/AddTracks(var/comingdir, var/goingdir, var/bloodcolor="#A10808")
		var/updated=0
		var/realgoing=goingdir<<4
		var/b=0
		var/t=world.time + TRACKS_CRUSTIFY_TIME

		var/datum/fluidtrack/track

		for(var/bi=0;bi<4;bi++)
			b=1<<bi
			if(comingdir&b)
				if(dirs&b)
					var/sid=setdirs["[b]"]
					track=stack[sid]
					if(track.wet==t && track.basecolor==bloodcolor)
						continue
					stack.Remove(track)
				track=new /datum/fluidtrack(b,bloodcolor,t)
				stack.Add(track)
				setdirs["[b]"]=stack.Find(track)
				updatedtracks |= b
				updated=1

			b=b<<4
			if(realgoing&b)
				if(dirs&b)
					var/sid=setdirs["[b]"]
					track=stack[sid]
					if(track.wet==t && track.basecolor==bloodcolor)
						continue
					stack.Remove(track)
				track=new /datum/fluidtrack(b,bloodcolor,t)
				stack.Add(track)
				setdirs["[b]"]=stack.Find(track)
				updatedtracks |= b
				updated=1

		dirs |= comingdir|realgoing
		if(updated)	update_icon()

	proc/update_icon()
		overlays.Cut()
		var/truedir=0
		for(var/datum/fluidtrack/track in stack)
			var/stack_idx=setdirs["[track.direction]"]
			var/state=coming_state
			truedir=track.direction
			if(truedir&240)
				state=going_state
				truedir=truedir>>4

			if(track.overlay)
				track.overlay=null

			var/cache_key="[track.basecolor]|[state]|[track.direction]"
			var/icon/I=null
			if(cache_key in fluidtrack_cache)
				I = fluidtrack_cache[cache_key]
			else
				I = new /icon(blood_icon_file, icon_state=state, dir=num2dir(truedir))
				fluidtrack_cache[cache_key]=I

			track.fresh=0
			track.overlay=I
			stack[stack_idx]=track
			overlays += I
		updatedtracks=0

/obj/decal/cleanable/blood/tracks/footprints
	name = "wet footprints"
	desc = "Whoops..."
	coming_state = "human1"
	going_state  = "human2"

/obj/decal/cleanable/bloodfx
	name = "blood trail"
	icon = 'icons/effects/blood.dmi'
	icon_state = "trails"
	desc = "What could it lead to?"
	anchored = 1.0
	layer = 2.0

	New()
		..()
		animate(src, color="#A0A0A0", time= 1200, easing = SINE_EASING)
		spawn(1200)	src.name = "dried [src.name]"
		icon = blood_icon_file
		return

/proc/num2dir(direction)
	switch(direction)
		if(1.0) return NORTH
		if(2.0) return SOUTH
		if(4.0) return EAST
		if(8.0) return WEST

/proc/reverse_direction(var/dir)
	switch(dir)
		if(NORTH)		return SOUTH
		if(NORTHEAST)	return SOUTHWEST
		if(EAST)		return WEST
		if(SOUTHEAST)	return NORTHWEST
		if(SOUTH)		return NORTH
		if(SOUTHWEST)	return NORTHEAST
		if(WEST)		return EAST
		if(NORTHWEST)	return SOUTHEAST

/turf/proc/AddTracks(var/typepath,var/comingdir,var/goingdir,var/bloodcolor="#A10808")
	if(istype(src,/turf/unsimulated/floor/pool))	return
	var/obj/decal/cleanable/blood/tracks/tracks = locate(typepath) in src
	if(!tracks)	tracks = new typepath(src)
	tracks.AddTracks(comingdir,goingdir,bloodcolor)

mob/var/
	track_blood = 0
	feet_blood_color

/obj/decal/cleanable/blood/HasEntered(mob/living/carbon/human/perp)
	if (!istype(perp) || istype(src,/obj/decal/cleanable/blood/tracks) || src.name == "dried blood")	return

	playsound(src.loc, 'sound/jbsounds/drop_flesh.ogg', rand(10,25), 1)
	if(ishuman(perp))
		var/mob/M = perp
		if(!M.lying && !M.stat && !M.paralysis)
			perp << "[SMAG]I stepped on [src.name]. [pick("Ugh","Disgusting","Why","Damn it","Gross","Eugh")]...[_S]"

	perp.track_blood = max(5,perp.track_blood)
	perp.feet_blood_color = ticker.round_special == "Killing Game" ? "#D52FB9" : "#A10808"

	if(perp.r_shoe)			perp.r_shoe.add_blood(perp)
	else if(perp.r_sock)	perp.r_sock.add_blood(perp)

	if(perp.l_shoe)			perp.l_shoe.add_blood(perp)
	else if(perp.l_sock)	perp.l_sock.add_blood(perp)

	perp.update_clothing()
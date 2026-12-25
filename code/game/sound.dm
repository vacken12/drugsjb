#define SENV_NONE -1
#define SENV_GENERIC 0
#define SENV_PADDED_CELL 1
#define SENV_ROOM 2
#define SENV_BATHROOM 3
#define SENV_LIVINGROOM 4
#define SENV_STONEROOM 5
#define SENV_AUDITORIUM 6
#define SENV_CONCERT_HALL 7
#define SENV_CAVE 8
#define SENV_ARENA 9
#define SENV_HANGAR 10
#define SENV_CARPETED_HALLWAY 11
#define SENV_HALLWAY 12
#define SENV_STONE_CORRIDOR 13
#define SENV_ALLEY 14
#define SENV_FOREST 15
#define SENV_CITY 16
#define SENV_MOUNTAINS 17
#define SENV_QUARRY 18
#define SENV_PLAIN 19
#define SENV_PARKING_LOT 20
#define SENV_SEWER_PIPE 21
#define SENV_UNDERWATER 22
#define SENV_DRUGGED 23
#define SENV_DIZZY 24
#define SENV_PSYCHOTIC 25

/proc/playsound(var/atom/source, soundin, vol as num, vary, extrarange as num, var/rt=0, var/gs=0)
	switch(soundin)
		if ("shatter") soundin = pick('sound/effects/Glassbr1.ogg','sound/effects/Glassbr2.ogg')
		if ("sparks") soundin = pick('sound/effects/sparks1.ogg','sound/effects/sparks2.ogg')
		if ("rustle") soundin = pick('sound/jbsounds/rustle1.ogg','sound/jbsounds/rustle2.ogg','sound/jbsounds/rustle3.ogg',\
		'sound/jbsounds/rustle4.ogg')
		if ("punch") soundin = pick('sound/jbsounds/generic1.ogg','sound/jbsounds/generic2.ogg',\
		'sound/jbsounds/generic3.ogg','sound/jbsounds/generic4.ogg','sound/jbsounds/generic5.ogg')
		if ("swing_hit") soundin = pick('sound/weapons/genhit1.ogg', 'sound/weapons/genhit2.ogg', 'sound/weapons/genhit3.ogg')
		if ("land") soundin = pick('sound/jbsounds/land1.ogg', 'sound/jbsounds/land2.ogg', 'sound/jbsounds/land3.ogg')
		if ("slam") soundin = pick('sound/jbsounds/bodyslam.ogg', 'sound/jbsounds/bodyslam2.ogg', 'sound/jbsounds/bodyslam3.ogg',\
		'sound/jbsounds/bodyslam4.ogg')
		if ("footstep") soundin = pick('sound/jbsounds/footstep1.ogg', 'sound/jbsounds/footstep2.ogg',\
		'sound/jbsounds/footstep3.ogg', 'sound/jbsounds/footstep4.ogg')
		if ("footstep_grass") soundin = pick('sound/jbsounds/footstep_grass1.ogg', 'sound/jbsounds/footstep_grass2.ogg',\
		'sound/jbsounds/footstep_grass3.ogg', 'sound/jbsounds/footstep_grass4.ogg')
		if ("eat") soundin = pick('sound/jbsounds/food_eat1.ogg', 'sound/jbsounds/food_eat2.ogg','sound/jbsounds/food_eat3.ogg')
		if ("phone_typing") soundin = pick('sound/jbsounds/phone_typing1.ogg', 'sound/jbsounds/phone_typing2.ogg', \
		'sound/jbsounds/phone_typing3.ogg')

		// ADULTS ONLY!
		if ("kiss") soundin = pick('sound/jbsounds/H/kiss1.ogg','sound/jbsounds/H/kiss2.ogg','sound/jbsounds/H/kiss3.ogg',\
		'sound/jbsounds/H/kiss4.ogg')
		if ("fuck") soundin = pick('sound/jbsounds/H/fuck1.ogg','sound/jbsounds/H/fuck2.ogg','sound/jbsounds/H/fuck3.ogg', \
		'sound/jbsounds/H/fuck4.ogg','sound/jbsounds/H/fuck5.ogg','sound/jbsounds/H/fuck6.ogg')
		if ("moan") soundin = pick('sound/jbsounds/H/moan1.ogg','sound/jbsounds/H/moan3.ogg', \
		'sound/jbsounds/H/moan4.ogg','sound/jbsounds/H/moan5.ogg')
		if ("moangag") soundin = pick('sound/jbsounds/H/moangag1.ogg','sound/jbsounds/H/moangag2.ogg','sound/jbsounds/H/moangag3.ogg', \
		'sound/jbsounds/H/moangag4.ogg')
		if ("suck") soundin = pick('sound/jbsounds/H/suck1.ogg','sound/jbsounds/H/suck2.ogg','sound/jbsounds/H/suck3.ogg', \
		'sound/jbsounds/H/suck4.ogg','sound/jbsounds/H/suck5.ogg','sound/jbsounds/H/suck6.ogg')


	var/sound/S = sound(soundin)
	S.wait = 0 //No queue
	S.channel = 0 //Any channel
	S.volume = vol
	if(rt)		S.channel = C_RINGTONE
	if(vary)	S.frequency = rand(32000, 55000)

	var/list/hearing_list = list()

	for (var/obj/closet/C in range(world.view+extrarange, source))	for(var/mob/M in C)	if(M.client)	hearing_list += M
	for (var/mob/M in range(world.view+extrarange, source))			if (M.client)						hearing_list += M
	if (gs)	for(var/mob/M in world)	if(!istype(M,/mob/new_player) && M.client && !(M in hearing_list))	hearing_list |= M

	for (var/mob/M in hearing_list)
		var/sound/S2 = S

		if(gs)
			if(!(M in range(world.view+extrarange,source)))
				if(S2.file == 'sound/jbsounds/boom1.ogg' || S2.file == 'sound/jbsounds/boom2.ogg')	S2.file = 'sound/jbsounds/boom_far.ogg'
				else if(S2.file == 'sound/jbsounds/gunshot.ogg')
					S2.file = (M.z == source.z) ? 'sound/jbsounds/gunshot_far.ogg' : 'sound/jbsounds/gunshot_far2.ogg'

		if(isarea(M.loc.loc))
			var/area/A = M.loc.loc
			S2.environment = A.soundenv
		else if(istype(M.loc,/obj/closet))
			S2.environment = SENV_UNDERWATER
		if(M.paralysis)	S2.environment = SENV_PSYCHOTIC

		if(isturf(source))
			S2.pan = max(-100, min(100, (source.x - M.x)/8.0 * 100))
			var/dist = get_dist(get_turf(M), source)
			if(dist > 1 && !gs)	S2.volume = floor(vol + ((vol/4) - vol) * (dist / world.view+max(extrarange,0)))

		var/cont = 0
		if(rt && M.client)
			for(var/sound/SND in M.client.SoundQuery())
				if(soundin == 'sound/jbsounds/phone_beep_bad.ogg')	continue
				if(SND.channel == C_RINGTONE)	cont = 1
		if(cont)	continue

		M << S2

/area/Entered(A)
	var/normal_sound = 'sound/jbsounds/TLG_hmm.ogg'
	var/looping_sound = 'sound/ambience/wind1.ogg'

	switch(ticker.round_special)
		if("Rainy Day")
			if(src.name == "Outside")	looping_sound = 'sound/ambience/rainloop1.ogg'
			else	looping_sound = 'sound/ambience/windrain1.ogg'
		if("Cold Winter")
			if(src.name == "Outside")	looping_sound = 'sound/ambience/snowloop1.ogg'
			else	looping_sound = 'sound/ambience/windsnow1.ogg'
		else if(src.name == "Outside")	looping_sound = 'sound/ambience/outsideloop.ogg'

	if (ismob(A))
		var/mob/M = A
		if (istype(M, /mob/new_player) || !M.client) return // || M.ear_deaf

		//Looping Sound
		switch(src.name)
			if("Cellar")				looping_sound = 'sound/ambience/cellar2.ogg'
			if("Freezer")				looping_sound = 'sound/ambience/windsnow1.ogg'
			if("Sauna")					looping_sound = 'sound/ambience/saunaloop.ogg'
			if("Student Council Room")	looping_sound = 'sound/music/playonthesands.ogg'
			if("Gym..?")				looping_sound = 'sound/music/beautifuldead.ogg'
		//  //   //  //

		//Normal  Sound
		switch(src.name)
			if("Cellar")
				normal_sound = pick('sound/ambience/cellar1.ogg','sound/ambience/cellar3.ogg','sound/ambience/cellar7.ogg',\
				'sound/ambience/cellar8.ogg')
			if("Outside")
				switch(clock.hours)
					if(6 to 19)
						normal_sound = pick('sound/ambience/outside1.ogg','sound/ambience/outside2.ogg','sound/ambience/outside5.ogg')
					if(20,21,22,23,24,0,1,2,3,4,5)
						normal_sound = pick('sound/ambience/outside2.ogg','sound/ambience/outside3.ogg','sound/ambience/outside4.ogg')
			else		normal_sound = pick('sound/ambience/cellar3.ogg','sound/ambience/cellar4.ogg','sound/ambience/cellar5.ogg'\
				,'sound/ambience/cellar6.ogg','sound/ambience/outside6.ogg')
		//  //   //  //

		if(looping_sound != M.client.looping_ambience)
			M.client.looping_ambience = looping_sound
			M.client.ambience_playing = 0

		// Constant background noises
		if (M && M.client && !M.client.ambience_playing)
			M.client.ambience_playing = 1
			var/sound/S = sound(looping_sound, repeat = 1, wait = 0, volume = M.client.ambience_volume, channel = C_AMBIENCE)
			S.environment = src.soundenv
			M << S
		//  //   //  //

		if (prob(35))
			if(M && M.client && !M.client.played)
				var/sound/S = sound(normal_sound, repeat = 0, wait = 0, volume = M.client.ambience_volume, channel = C_LOBBY)
				S.environment = src.soundenv
				M << S
				M.client.played = 1
				spawn(500)	if(M && M.client)	M.client.played = 0

/client/proc/play_lobby_music(var/play=1)
	if(!ticker || !ticker.login_music)	return
	var/sound/S = sound(play ? ticker.login_music : null, repeat = 0, wait = 0, volume = 75, channel = C_LOBBY)
	S.environment = -2
	src << S

/client/proc/play_sound()
	set category = "Special Verbs"
	set name = "Play Global Sound"

	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	var/sound/uploaded_sound = input("Pick a sound:","Pick a sound") as null|sound
	if(uploaded_sound)
		log_admin("[key_name(src)] played global sound [uploaded_sound]")
		message_admins("[key_name_admin(src)] played global sound [uploaded_sound]", 1)
		for(var/mob/M in world)	if(M.client)	M << sound(uploaded_sound,0,1,C_ADMIN,80)

/client/proc/play_sound_local()
	set category = "Special Verbs"
	set name = "Play Local Sound"

	if(!src.authenticated || !src.holder)
		src << "Only administrators may use this command."
		return

	var/sound/uploaded_sound = input("Pick a sound:","Pick a sound") as null|sound
	if(uploaded_sound)
		log_admin("[key_name(src)] played local sound [uploaded_sound]")
		message_admins("[key_name_admin(src)] played local sound [uploaded_sound]", 1)
		playsound(get_turf(src.mob), uploaded_sound, 50, 0, 0)
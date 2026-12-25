var/global/datum/controller/gameticker/ticker

#define GAME_STATE_PREGAME		1
#define GAME_STATE_SETTING_UP	2
#define GAME_STATE_PLAYING		3
#define GAME_STATE_FINISHED		4

/datum/controller/gameticker
	var/current_state = GAME_STATE_PREGAME

	var/hide_mode = 0
	var/datum/game_mode/mode = null
	var/login_music
	var/list/datum/mind/minds = list()
	var/round_special = null
	var/RS_mod = null
	var/pregame_timeleft = 0
	var/playercount = 0.0


/datum/controller/gameticker/proc/pregame()
	set background = 1

	pregame_timeleft = 60

	while(current_state == GAME_STATE_PREGAME)
		sleep(10)
		if(going)	pregame_timeleft--

		var/n = 0
		for(var/mob/M in world)	if(M.client)	n++
		playercount = n

		if(pregame_timeleft == 10)
			var/hint= pick("Alt Click somebody to hand your held item over to them.","Drag yourself onto a door to knock on it.",\
"Dead Apostles can not stand sunlight.","Steel nails can be combined with a hammer and then used on bats and planks.",\
"Pressing Rest while prone will make you recover faster.","Pressing Resist is faster than attempting to move out of a person's grip.",\
"Culprits can earn favour with Kuromaru through Yen.","Ghouls can attack Students' corpses to convert them.",\
"Tape can restrain or gag depending on your targeted limb.","The Incinerator can permanently get rid of items and bodies.",\
"Sleeping in the Infirmary can heal your wounds.","The lock on the incinerator can be corroded.","The circuit breaker can be locked.",\
"Intelligent students can discern special information about Sensei's Corpse.","Type \"Succumb\" to die while in critical condition.",\
"Glass shards and tape can be combined to craft makeshift weapons.")
			for (var/mob/new_player/NP in world)
				if (NP.client)
					NP << "<BR><FONT SIZE=3>[SCYA]<B>JB High Tip:</B>[_S] <FONT COLOR=white><I>[hint]</I></FONT></FONT>"
					NP << sound('sound/jbsounds/buttonclick.ogg',volume=80)

		if(pregame_timeleft <= 0)	current_state = GAME_STATE_SETTING_UP

	spawn setup()

/datum/controller/gameticker/proc/setup()
	//Create and announce mode
	if(master_mode=="secret")	src.hide_mode = 1
	if((master_mode=="random") || (master_mode=="secret"))	src.mode = config.pick_random_mode()
	else	src.mode = config.pick_mode(master_mode)

	if(hide_mode)
		var/modes = sortList(config.get_used_mode_names())
		world << "<B>The current game mode is - Secret!</B>"
		world << "<B>Possibilities:</B> [english_list(modes)]"
	else	src.mode.announce()

	//Configure mode
	var/can_continue = src.mode.pre_setup()
	if(!can_continue)
		del(mode)
		current_state = GAME_STATE_PREGAME
		world << "<B>Error setting up [master_mode].</B> Reverting to pre-game lobby."
		spawn pregame()
		return 0
	pick_round_special()
	setup_teacher()

	//Create player characters and transfer them
	create_characters()
	add_minds()
	equip_characters()

	//Misc
	round_special()
	mind_relations()
	light_controller = new/datum/lightcontroller()

	current_state = GAME_STATE_PLAYING
	spawn(0)
		mode.post_setup()
		determine_computer_password()

		for(var/mob/living/carbon/human/H in world)
			if(H.mind)
				if(H.mind.accomplice_to)							H << sound('sound/jbsounds/roundstart_accomplice.ogg', volume=65)
				else if(H.mind.special_role == "traitor")			H << sound('sound/jbsounds/roundstart_culprit.ogg', volume=65)
				else if(H.mind.special_role == "Dead Apostle")		H << sound('sound/jbsounds/roundstart_vampire.ogg', volume=65)
				else if(H.mind.special_role == "Burial Agent")		H << sound('sound/jbsounds/roundstart_priest.ogg', volume=65)
				else if(H.mind.special_role == "ITBE Operative")	H << sound('sound/jbsounds/roundstart_itbe.ogg', volume=65)
				else if(H.mind.special_role == "Parasite")			H << sound('sound/jbsounds/roundstart_parasite.ogg', volume=65)
				else if(H.mind.special_role == "Parasite Hunter")	H << sound('sound/jbsounds/roundstart_hunter.ogg', volume=65)
				else if(H.mind.special_role == "Mastermind")		H << sound('sound/jbsounds/roundstart_accomplice.ogg', volume=65)
				else if(H.mind.special_role == "Sleeper")			H << sound('sound/jbsounds/roundstart_sleeper.ogg', volume=65)
				else if(H.mind.special_role == "C.P.S. Agent")		H << sound('sound/jbsounds/roundstart_heist_cps.ogg', volume=65)
				else if(H.mind.special_role == "B.G.S. Agent")		H << sound('sound/jbsounds/roundstart_heist_bgs.ogg', volume=65)
				else if(H.mind.special_role == "D.O.S. Agent")		H << sound('sound/jbsounds/roundstart_heist_dos.ogg', volume=65)

				else if(H.mind.assigned_role == "Delinquent")		H << sound('sound/jbsounds/roundstart_delinquent.ogg', volume=65)
				else if(ticker.mode.name == "Distrust")				H << sound('sound/jbsounds/roundstart_accomplice.ogg', volume=0)
				else if(ticker && ticker.round_special == "Pool Episode")
					H << sound('sound/music/beautifulruin.ogg', wait=1, channel=C_SUMMER, volume=65)
					H << sound('sound/music/beautifulruin.ogg', wait=1, channel=C_SUMMER, volume=65)
				else												H << sound('sound/jbsounds/roundstart_suspect.ogg', volume=65)

				if(H.mind.accomplice_to || (H.mind.special_role in list("traitor","ITBE Operative","Parasite","Mastermind","Sleeper")))
					if(mode.teacher_name)
						var/A = "outside the school premises"
						for(var/obj/decal/teachers_body/T in world)
							if(isarea(T.loc.loc))
								A = "at the [T.loc.loc.name]"
								if(istype(T.loc.loc, /area/outside))	A = (T.z == 4) ? "on the rooftop" : "outside"
						H.mind.store_memory("<B>[mode.teacher_name]-Sensei</B>'s body was left [A].")

		for(var/mob/noise/N in world)
			if(N.mind && N.mind.special_role == "Grey Noise")
				N << sound('sound/jbsounds/roundstart_greynoise.ogg', volume=65)

	spawn master_controller.process()

/datum/controller/gameticker

	proc/create_characters()
		for(var/mob/new_player/player in world)
			if(player.ready)
				if(player.mind)
					player.create_character()
					del(player)

	proc/add_minds()
		for(var/mob/living/carbon/human/player in world)
			if(player.mind)
				ticker.minds += player.mind

	proc/equip_characters()
		for(var/mob/living/carbon/human/player in world)
			if(player.mind && player.mind.assigned_role)
				if(player.mind.assigned_role != "MODE")
					player.Equip_Rank(player.mind.assigned_role)
					mode.playing_current_round.Add(player.mind)

		for(var/mob/noise/player in world)
			if(player.mind && player.mind.special_role == "Grey Noise")	player.loc = locate("landmark*Observer-Start")

	proc/mind_relations()
		for(var/datum/mind/M in minds)	M.set_relations()

	proc/setup_teacher()
		var/turf/T = pick(teacher_spawn)
		var/blood_tiles = list()

		for(var/turf/T2 in range(1,T))	blood_tiles += T2

		for(var/i=0,i<5,i++)
			var/turf/T3 = pick(blood_tiles)
			new/obj/decal/cleanable/blood(T3)
			blood_tiles -= T3

		new/obj/decal/teachers_body(T)

	proc/process()
		if(current_state != GAME_STATE_PLAYING)	return 0

		clock.tick()
		mode.process()

		if(mode.check_finished())
			current_state = GAME_STATE_FINISHED

			spawn
				declare_completion()

			spawn(50)
				var/reboot_time = 60
				var/roundend_sound_miliseconds = 70
				if(mode.heist_dos_win)	reboot_time = 25
				world << "[SRED]<B>Restarting in [reboot_time] seconds.</B>[_S]"
				sleep((reboot_time*10)-roundend_sound_miliseconds)
				world << 'sound/jbsounds/new_round_1.ogg'

				var/obj/O = new/obj/overlay/logotype()
				O.appearance_flags = NO_CLIENT_COLOR
				O.screen_loc = "WEST-1,SOUTH"
				O.layer = 90
				O.alpha = 0
				animate(O, alpha=255, time=20, easing = SINE_EASING)
				for(var/i=0 to roundend_sound_miliseconds)
					spawn(i)
						O.maptext_x = prob(60) ? 0 : rand(-1,1)
						O.maptext_y = prob(60) ? 0 : rand(-1,1)
				for(var/mob/M in world)
					if(!M.client || istype(M,/mob/new_player))	continue
					M.client.screen += O
					M << browse(null, "window=delirium_pc")
					animate(M.client, color="#000000", time=20, easing = SINE_EASING)

				sleep(roundend_sound_miliseconds)
				world.Reboot()

		return 1

/datum/controller/gameticker/proc/declare_completion()
	mode.declare_completion()
	return 1
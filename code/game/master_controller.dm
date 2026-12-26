var/global/datum/controller/game_controller/master_controller

datum/controller/game_controller
	var/processing = 1
	var/startingtime

	proc
		setup()
		process()

	setup()
		if(master_controller && (master_controller != src))	del(src)
		sleep(1)

		var/start_time = world.timeofday
		clock.hour_lum(1)
		lighting_process_all()
		startingtime = (world.timeofday-start_time)/10

		if(!ticker)	ticker = new /datum/controller/gameticker()

		spawn
			ticker.login_music = pick('sound/music/rei1.ogg','sound/music/corpseparty.ogg','sound/music/kumakuro.ogg',\
			'sound/music/dreaminthedarkness.ogg')
			for(var/mob/new_player/N in world)	if(N.client)	N.client.play_lobby_music(N.client.lobby_music)

			ticker.pregame()

	process()

		if(!processing)	return 0
		var/start_time = world.timeofday
		sleep(-1)
		for(var/mob/M in world)						M.Life()
		sleep(-1)
		for(var/obj/machinery/machine in machines)	machine.process()
		sleep(-1)
		sleep(1)
		for(var/obj/item/item in processing_items)	item.process()
		for(var/atom/float in floating_atoms)	float_animation(float)
		sleep(-1)
		ticker.process()
		for(var/datum/sex_controller/S in sex_controllers)
			S.process()
		sleep(world.timeofday+10-start_time)
		spawn process()
		return 1
/var/list/lighting_update_lights = list()
/var/list/lighting_update_overlays = list()
/var/list/all_lighting_overlays = list()

/proc/create_lighting_overlays(zlevel = 0)
	var/state = "light[LIGHTING_RESOLUTION]"
	var/area/A

	for(var/turf/T in world)
		if(T.dynamic_lighting)
			A = T.loc
			if(A.lighting_use_dynamic)
				#if LIGHTING_RESOLUTION == 1
				var/atom/movable/lighting_overlay/O = new(T)
				O.icon_state = state
				all_lighting_overlays |= O
				T.lighting_overlays |= O
				#else
				for(var/i = 0; i < LIGHTING_RESOLUTION; i++)
					for(var/j = 0; j < LIGHTING_RESOLUTION; j++)
						var/atom/movable/lighting_overlay/O = new(T)
						O.pixel_x = i * (32 / LIGHTING_RESOLUTION)
						O.pixel_y = j * (32 / LIGHTING_RESOLUTION)
						O.xoffset = (((2*i + 1) / (LIGHTING_RESOLUTION * 2)) - 0.5)
						O.yoffset = (((2*j + 1) / (LIGHTING_RESOLUTION * 2)) - 0.5)
						O.icon_state = state
						all_lighting_overlays |= O
						T.lighting_overlays |= O
				#endif

/proc/lighting_process_all()
	set background = 1

	for(var/datum/light_source/L in lighting_update_lights)
		if(L.needs_update)
			if(L.destroyed)
				L.remove_lum()
			else if(L.check() || L.force_update)
				L.remove_lum()
				L.apply_lum()
				L.force_update = 0
			L.needs_update = 0

	lighting_update_lights.Cut()

	for(var/atom/movable/lighting_overlay/O in lighting_update_overlays)
		if(O.needs_update)
			O.update_overlay()
			O.needs_update = 0

	lighting_update_overlays.Cut()

var/global/datum/controller/game_controller/light_controller
/datum/lightcontroller
	proc/process()
		set background = 1
		var/start_time = world.timeofday
		lighting_process_all()
		sleep(world.timeofday+4-start_time)
		spawn process()
		return 1

	New()
		process()
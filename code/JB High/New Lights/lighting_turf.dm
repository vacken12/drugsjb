/turf
	var/list/affecting_lights
	var/list/lighting_overlays[0]

/turf/proc/reconsider_lights()
	for(var/datum/light_source/L in affecting_lights)
		L.force_update()

/turf/proc/lighting_clear_overlays()
	for(var/atom/movable/lighting_overlay/L in lighting_overlays)
		lighting_overlays -= L
		all_lighting_overlays -= L
		lighting_update_overlays -= L //Incase the overlay gets deleted after being queued up for updating.
		L.needs_update = 0
		L.loc = null

/turf/proc/get_lumcount(var/minlum = 0, var/maxlum = 1)
	if(!dynamic_lighting)
		return 0.5

	if(!lighting_overlays.len)
		return

	var/totallums = 0
	for(var/atom/movable/lighting_overlay/L in lighting_overlays)
		totallums += (L.lum_r + L.lum_g + L.lum_b) / 3

	totallums /= lighting_overlays.len //Get the average, used for higher resolutions of lighting.

	totallums = (totallums - minlum) / (maxlum - minlum)

	return Clamp(totallums, 0, 1)

/turf/proc/update_lumcount(delta_r, delta_g, delta_b)
	for(var/atom/movable/lighting_overlay/L in lighting_overlays)
		L.update_lumcount(delta_r, delta_g, delta_b)

/turf/Entered(atom/movable/Obj, atom/OldLoc)
	. = ..()

	if(Obj)
		if(Obj.opacity)	reconsider_lights()

/turf/Exited(atom/movable/Obj, atom/newloc)
	. = ..()

	if(Obj)
		if(Obj.opacity)	reconsider_lights()
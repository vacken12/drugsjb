/world
	name = "-JB HIGH-"
	status = "Join so fast"
	hub = "Exadv1.spacestation13"
	hub_password = "kMZy3U5jJHSiBQjr"
	visibility = 1

	mob = /mob/new_player
	turf = /turf/unsimulated/void
	area = /area
	cache_lifespan = 0
	view = "15x15"
	tick_lag = 0.5
	sleep_offline = 1

/world/proc/update_status()
	var/s = ""
	var/n = 0

	s += "<b><a href='[DC]'>JB HIGH: [subtitle]</a></b>\]<BR>";

	s += "<b>Mode:</b> "
	if(!ticker)				s += "<i>Starting...</i><BR>"
	else if(ticker.mode)	s += "<i>[(ticker.hide_mode) ? "???" : capitalize(ticker.mode.name)]</i><BR>"
	else					s += "<i>In Lobby</i><BR>"

	for(var/mob/M in world)	if(M.client)	n++
	s += "<b>Players:</b> <i>[n]</i><BR>"

	s += "\[A murder has occured on school grounds.. Who could be the perpetrator?!"
	src.status = s

/client/tick_lag = 0.2
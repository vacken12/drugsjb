/world/proc/load_mode()
	var/text = file2text("data/mode.txt")
	if (text)
		var/list/lines = dd_text2list(text, "\n")
		if (lines[1])
			master_mode = lines[1]
			diary << "Saved mode is '[master_mode]'"

/world/proc/save_mode(var/the_mode)
	var/F = file("data/mode.txt")
	fdel(F)
	F << the_mode

/world/proc/load_rules()
	rules = file2text("config/rules.html")
	if (!rules)	rules = "<html><head><title>Rules</title><body>There are no rules! Go nuts!</body></html>"

/world/proc/load_admins()
	var/text = file2text("config/admins.txt")
	if (!text)
		diary << "Failed to load config/admins.txt\n"
	else
		var/list/lines = dd_text2list(text, "\n")
		for(var/line in lines)
			if (!line)	continue

			if (copytext(line, 1, 2) == ";")	continue

			var/pos = findtext(line, " - ", 1, null)
			if (pos)
				var/m_key = copytext(line, 1, pos)
				var/a_lev = copytext(line, pos + 3, length(line) + 1)
				admins[m_key] = a_lev
				diary << ("ADMIN: [m_key] = [a_lev]")

/world/proc/load_configuration()
	config = new /datum/configuration()
	config.load("config/config.txt")
	abandon_allowed = config.respawn

/world/New()
	src.load_configuration()
	//sweater_color = "#[pick("00388C","A00000","15550F","402008","28283C")]"

	src.load_mode()
	src.load_rules()
	src.load_admins()

	src.update_status()

	create_lighting_overlays()

	clock = new /datum/clock()
	var/list/subtitles = dd_file2list("config/subtitles.txt")
	if(subtitles.len)	subtitle = pick(subtitles)
	..()

	sleep(5)

	plmaster = new /obj/overlay(  )
	plmaster.icon = 'icons/effects/tile_effects.dmi'
	plmaster.icon_state = "plasma"
	plmaster.layer = FLY_LAYER
	plmaster.mouse_opacity = 0

	slmaster = new /obj/overlay(  )
	slmaster.icon = 'icons/effects/tile_effects.dmi'
	slmaster.icon_state = "sleeping_agent"
	slmaster.layer = FLY_LAYER
	slmaster.mouse_opacity = 0

	src.update_status()

	master_controller = new /datum/controller/game_controller()
	spawn(-1) master_controller.setup()
	return


var/last_round = 0

/world/Reboot(var/reason)
	for(var/mob/living/carbon/human/lordjb/JB in world)	JB << output(null, "output")

	var/X = (last_round == 1) ? \
	pick("PITIFULLY BORING. I HOPE MY PUPILS DO BETTER TOMORROW.","SAVING THE CREATIVITY FOR TOMORROW?","I'LL SEE YOU TOMORROW.", "YAWN...",\
"I HOPE YOU WON'T KEEP DISAPPOINTING YOUR AUDIENCE.","WAS THAT THE BEST YOU COULD MUSTER?","I THINK YOU ALL NEED A BREAK.","OFF TO A BAD \
START.") : \
	pick("THAT'S ENOUGH.","I'LL SEE YOU NEXT WEEKEND.","TIME TO TURN OFF THE CHANNEL.","I'M GETTING TIRED OF THESE RE-RUNS.",\
"THIS IS A NEW JB LOW.","A SHAMEFUL PERFORMANCE OVERALL.","THAT WASN'T SO BAD.","ARE YOU HAPPY WITH HOW THINGS TURNED OUT?","ABOUT TIME. \
OFF WITH YOU.")

	for(var/client/C)
		if(last_round)	C << "\icon[icon('icons/mob/JB_chaticon.dmi',"KURO")] <B>Kuromaru</B> says, \"<pre class='system system'>[X]</pre>\""
		else			C << "<HR>"

	if(last_round)
		del(src)
		return
	..(reason)

/atom/proc/on_reagent_change()
	return

/atom/proc/Bumped(AM as mob|obj)
	return

/atom/movable/Bump(var/atom/A as mob|obj|turf|area, yes)
	if (A && yes)
		A.last_bumped = world.timeofday
		A.Bumped(src)
	return
	..()
	return

/mob/verb/point(atom/target as obj|mob|turf in view())
	set name = "Point at"
	set category = null

	if (!target || !isturf(usr.loc) || usr.stat != 0 || usr.restrained() || !get_turf(usr)) return

	var/A = chaticon(target, name=1, an=0)
	var/B = "the "

	if(target == usr.l_hand)		A += " in [his(usr)] left hand"
	else if(target == usr.r_hand)	A += " in [his(usr)] right hand"
	else if(target.loc == usr)		B =  "[his(usr)] "
	else if(ismob(target) || istype(target, /obj/decal/teachers_body))	B = ""

	var/P = image('icons/mob/screen1.dmi', ismob(target.loc) ? target.loc : target, "arrow")
	spawn (25)	del(P)

	var/list/L = viewers(src)
	if(isnoise(src))
		var/mob/noise/N = src
		if( N.H && !(N.H in L) && (N.H in view(src)) )	L.Add(N.H)

	for(var/mob/M in L)
		M.show_message("[chaticon(usr)] points to [B][A].", 1)
		if(P && M.client)	M << P
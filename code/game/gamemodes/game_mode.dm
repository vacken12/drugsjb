/datum/game_mode
	var/name = "invalid"
	var/config_tag = null
	var/probability = 1
	var/list/datum/mind/traitors = list()
	var/list/datum/mind/playing_current_round = list()
	var/teacher_name = ""
	var/heist_dos_win = 0.0

/datum/game_mode/proc/announce()
	world << "<B>[src] did not define announce()</B>"

/datum/game_mode/proc/pre_setup()
	return 1

/datum/game_mode/proc/post_setup()
	if(!teacher_name)	teacher_name = "[pick(first_names_male)]"

/datum/game_mode/proc/process()

/datum/game_mode/proc/check_finished()
	if(ticker.current_state == 4) //GAME_STATE_FINISHED
		return 1
	return 0

/datum/game_mode/proc/declare_completion()
	world << "<HR>"
	world << "<FONT SIZE=4><CENTER>END OF THE [uppertext(teacher_name)]-SENSEI THEORY.</CENTER></FONT>"
	world << "<CENTER><FONT SIZE=1><B>Round Special:</B> [ticker.round_special]</FONT><BR>The Suspects were:</CENTER>"

	for(var/datum/mind/player in playing_current_round)
		if(player.current)
			var/A = "<FONT COLOR=[!player.current.stat ? "#00FF00>(ALIVE" : "#404040>(DEAD"])</FONT>"
			var/K = "<FONT COLOR=#0000FF>([player.key])</FONT>"
			var/S = ""
			var/T = ""

			if (player.current.stat == 2 || src.heist_dos_win)					A = "<FONT COLOR=#404040>(DEAD)</FONT>"
			else if (player.current.stat == 1 && player.current.health > 0)		A = "<FONT COLOR=#A01010>(CRITICAL)</FONT>"
			else 	A = "<FONT COLOR=#00FF00>(ALIVE)</FONT>"

			if(player.assigned_role == "Student Council Member" || player.assigned_role == "Student Council President")
				S += "(S.C. [player.assigned_role == "Student Council Member" ? "MEMBER" : "PREZ"]) "
			else if(player.assigned_role == "Delinquent")	S += "(DELINQUENT) "
			else if(player.assigned_role == "Deflowerer")	S += "(DEFLOWERER) "
			else if(player.assigned_role == "Deflowered")	S += "[SSEX](DEFLOWERED)[_S] "
			else if(player.assigned_role == "Intact")		S += "[SSEX](INTACT)[_S] "
			else if(player.assigned_role == "Pervert")		S += "[SSEX](PERVERT)[_S] "
			else if(player.assigned_role == "Esper")		S += "[SGRE](ESPER)[_S] "
			else if(player.assigned_role == "Suicide Club")	S += "(SUICIDE CLUB) "
			else if(player.assigned_role == "Target")		S += "(CLUB'S TARGET) "

			if(player.special_role == "Sleeper" && player.current.G)
				var/coinflip = prob(50)
				var/gn_key = player.current.G.key
				K = "<FONT COLOR=#0000FF>([coinflip ? player.key : gn_key]/[coinflip ? gn_key : player.key])</FONT>"

			if(player.accomplice_to)							S += "(ACCOMPLICE)"
			else if(player.special_role == "traitor")			S += "(CULPRIT)"
			else if(player.special_role == "Dead Apostle")		S += "(DEAD APOSTLE)"
			else if(player.special_role == "Burial Agent")		S += "(BURIAL AGENT)"
			else if(player.special_role == "ITBE Operative")	S += "(ITBE)"
			else if(player.special_role == "Ghoul")				S += "(GHOUL)"
			else if(player.special_role == "Parasite Hunter")	S += "(HUNTER)"
			else if(player.special_role == "Parasite")			S += "(PARASITE)"
			else if(player.special_role == "Mastermind")		S += "(MASTERMIND)"
			else if(player.special_role == "Sleeper")			S += "(SLEEPER)"
			else if(player.special_role == "C.P.S. Agent")		S += "(C.P.S. AGENT)"
			else if(player.special_role == "D.O.S. Agent")		S += "(D.O.S. AGENT)"
			else if(player.special_role == "B.G.S. Agent")		S += "(B.G.S. AGENT)"

			if(ticker && ticker.mode && ticker.mode.name == "Distrust" && ishuman(player.current))
				var/mob/living/carbon/human/H = player.current
				if(istype(H.neck,/obj/item/clothing/neck/collar))
					var/obj/item/clothing/neck/collar/C = H.neck
					T = " ([C.counter])"

			world << "[chaticon(player.current, rn=1, x=1)] [A] [K] [SRED][S][_S][T]"
			if(src.heist_dos_win)	player.current.gib()
		else
			world << "<B>[player.key]</B> (body destroyed)"

	var/list/L = list()
	for(var/obj/item/weapon/paper/P in world)
		if(P.info)	L += "<a href='byond://?src=\ref[P];roundendread=1'>\icon[P] [P.name][isobj(P.loc) ? " ([P.loc.name])" : ""]</a>"
	if(L.len)	world << "<BR><BR><B>Student Memoirs</B>: [english_list(L)]"

	if(output)
		for(var/obj/jbcomputer/C in world)
			world << "<BR><BR><B>JBChan</B>: <a href='byond://?src=\ref[C];jbchan=1'>\icon[C] Read Log</a>"
			break

	if(ticker)
		if(ticker.minds.len)
			var/list/L2 = list()
			for(var/datum/mind/M in ticker.minds)
				if(!M.current || !M.relations.len)	continue
				for(var/R in M.relations)
					if(M.relations[R] == "Crush")
						L2.Add("[SSEX][chaticon(M.current, rn=1, x=1)] loves [chaticon(mob_get(R), rn=1, x=1)]![_S]")
			if(L2.len)	world << "<BR><BR><B>Wall of Love:</B> [english_list(L2)]"
		if(ticker.mode && ticker.mode.name == "Heist")
			var/obj/machinery/nuke/N = locate(/obj/machinery/nuke) in world
			world << "<BR>"
			if(N)
				var/obj/item/weapon/fissioncase/FS = locate(/obj/item/weapon/fissioncase) in world
				if(FS && FS.core)
					var/mob/living/carbon/human/H = null
					for(var/mob/living/carbon/human/H2 in world)	if(H2.mind && H2.mind.special_role == "B.G.S. Agent")	H = H2
					if(H && !H.stat && get_turf(FS) == get_turf(H))
						world << "[SRED]<B>HEIST:</B>[_S] [SGRN]The <B>B.G.S. Agent</B> has <B>successfully heisted JB High</B>![_S]"
					else
						world << "[SRED]<B>HEIST:</B>[_S] The <B>B.G.S. Agent</B> has <B><U>unsuccessfully</U> \
						heisted JB High</B>!"
				else if (N.icon_state == "nuke_CPS_4")
					world << "[SRED]<B>HEIST:</B>[_S] [SGRN]The <B>C.P.S. Agent</B> has managed to <B>save JB High</B>![_S]"
				else if (src.heist_dos_win)
					world << "[SRED]<B>HEIST:</B>[_S] [SGRN]The <B>D.O.S. Agent</B> has managed to <B>destroy JB High</B>![_S]"

					var/obj/decal/fun_image/cinematic = new(ticker)
					cinematic.screen_loc = "WEST,SOUTH to EAST,NORTH"
					cinematic.icon = 'icons/mob/screen1.dmi'
					cinematic.icon_state = "dos_end_loop"
					cinematic.layer = 88
					cinematic.name = ""
					cinematic.mouse_opacity = 0.0

					var/obj/decal/fun_image/cinematic2 = new(ticker)
					cinematic2.screen_loc = "1,1"
					cinematic2.icon = 'icons/misc/fullscreen3.dmi'
					cinematic2.icon_state = "youlost"
					cinematic2.layer = 89
					cinematic2.name = ""
					cinematic2.mouse_opacity = 0.0
					cinematic2.alpha = 0.0
					spawn(100)	animate(cinematic2, alpha=195, time=120, easing = SINE_EASING)

					for(var/mob/M in world)
						if(istype(M, /mob/new_player))	continue
						if(M.client && M.client.screen)
							M.client.screen += cinematic
							M << 'sound/jbsounds/heist_dos_win.ogg'
							spawn(120)	if(M && M.client && M.client.screen)	M.client.screen += cinematic2
					flick("dos_end", cinematic)

				else
					world << "[SRED]<B>HEIST:</B>[_S] [SRED]None of the agents succeeded in their objectives. JB High remains safe![_S]"
			else
				world << "[SRED]<B>HEIST:</B>[_S] [SRED]None of the agents succeeded in their objectives. JB High remains safe![_S]"

	world << "<HR>"

	return 1

proc/mob_get(name)
	if(name)	for(var/mob/living/carbon/human/M in world)	if(M.real_name == name)	return M
	return
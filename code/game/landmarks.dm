/obj/landmark/New()
	..()
	src.tag = "landmark*[name]"
	src.invisibility = 101

	switch(name)
		if ("start")
			newplayer_start += src.loc
			del(src)
		if ("JoinLate")
			latejoin += src.loc
			del(src)
		if ("teacherSpawn")
			teacher_spawn += src.loc
			del(src)
		if ("saunasteam")
			for(var/obj/machinery/sauna/S in range(5,src))
				S.steam = src.loc
				del(src)
				break
	return 1

/obj/landmark/start/New()
	..()
	src.tag = "start*[src.name]"
	src.invisibility = 101

	if (src.loc && istype(src.loc,/turf))
		switch (src.name)
			if ("SCR")		scouncil_spawn.Add(src)
			if ("DQN")		delinqns_spawn.Add(src)
			if ("Distrust")	distrust_spawn.Add(src.loc)
			if ("Pool")		pooldays_spawn.Add(src)
			if ("Student")	student_spawn.Add(src)
	return 1

/obj/landmark/start/scouncil/name = "SCR"
/obj/landmark/start/delinqns/name = "DQN"
/obj/landmark/start/distrust/name = "Distrust"
/obj/landmark/start/pooldays/name = "Pool"
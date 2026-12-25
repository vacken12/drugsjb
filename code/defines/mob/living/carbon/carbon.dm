var/list/stats = list("POW","INT","HEC","STA","HT")

/mob/living/carbon/
	gender = MALE

	var/special  = "None"
	var/homeroom = null
	var/closeEye = 0
	var/sleepInt = 0
	var/footstep = 0
	var/energy   = 0.0
	var/hall_cha = 0.0
	var/stat_POW = 0.0 /*POWER*/						//damage, strength checks in scuffles etc
	var/stat_INT = 0.0 /*INTELLECTUAL CAPACITY*/		//breaking out of cuffs, lockpicking, reading time
	var/stat_HEC = 0.0 /*HAND EYE COORDINATION*/		//progress bar speed, defense rolls against attacks, blade dmg
	var/stat_HT  = 0.0 /*HORMONAL TESTOSTERONE*/		//damage resistance, sleep healing restoration
	var/stat_STA = 0.0 /*STAYING POWER*/				//energy max + restoration
	var/list/stat_debuffs = list("POW"=0,"INT"=0,"HEC"=0,"HT"=0,"STA"=0)

/mob/living/carbon/proc/stat_alt(var/sta, var/num, var/dur)
	if(istext(sta) && isnum(num) && (sta in src.stat_debuffs) )
		src.stat_debuffs[sta] += num
		if(dur)	spawn(dur)	if(src)	stat_alt(sta, num*-1)

/mob/living/carbon/proc/get_stat(var/sta)
	if(istext(sta) && (sta in src.stat_debuffs) )
		switch(sta)
			if("POW")	return src.stat_POW + src.stat_debuffs["POW"]
			if("INT")	return src.stat_INT + src.stat_debuffs["INT"]
			if("HEC")	return src.stat_HEC + src.stat_debuffs["HEC"]
			if("STA")	return src.stat_STA + src.stat_debuffs["STA"]
			if("HT")	return src.stat_HT  + src.stat_debuffs["HT"]

/mob/living/carbon/proc/update_energy(var/num as num)
	var/max_energy = src.get_stat("STA") * 20
	if(ishuman(src) && num < 0)
		var/mob/living/carbon/human/H = src
		if(H.fix_dir)	num *= rand(1,3)
	energy = max(0,min(max_energy,energy+num))
	if (sta_bar)	sta_bar.icon_state = "[ceil(src.energy/src.get_stat("STA"))]"
	if (ishuman(src) && energy_percentage(src) <= 5)
		var/mob/living/carbon/human/H = src
		if(H.fix_dir)	H.fight_mode()

proc/energy_percentage(var/M as mob)
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		var/cur_energy = 100*C.energy
		var/max_energy = C.get_stat("STA") * 20

		return floor(cur_energy / max_energy)

/mob/living/carbon/human/proc/fight_mode()
	fix_dir = !fix_dir

	if(energy_percentage(src) <= 5)
		if(!src.fix_dir)	src << "[SMAG]I'm too tired to keep fighting...[_S]"
		fix_dir = 0

	if(src.client)	src.client.mouse_pointer_icon = src.fix_dir ? 'icons/misc/cursor.dmi' : null

	var/sfile = 'sound/music/clocktower.ogg'
	if(src.mind)
		switch(src.mind.special_role)
			if("Sleeper")	sfile = 'sound/music/goldenslaughterer.ogg'

	src << sound((fix_dir ? sfile : null),repeat=1,volume=80,channel=C_COMBAT)
	if(src.fight_icon)	src.fight_icon.icon_state = "fight[fix_dir ? "1" : "0"]"
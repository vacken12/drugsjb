/world/New()
	..()

	diary = file("data/logs/[time2text(null, "YYYY/MM-Month/DD-Day")].log")
	diary << ""
	diary << ""
	diary << "Starting up. [time2text(null, "hh:mm.ss")]"
	diary << "---------------------"
	diary << ""

	jobban_loadbanfile()
	jobban_updatelegacybans()
	LoadBans()
	whitelisted_ckeys = sortList(visits + bums + hobos + juniors + contrib + eiserne + masters + lord_jb)
	if(isfile(file("data/whitelistedckeys.txt")))	fdel(file("data/whitelistedckeys.txt"))
	var/F = file("data/whitelistedckeys.txt")
	for(var/A in whitelisted_ckeys)	F << A

/world/Topic(T, addr, master, key)
	diary << "TOPIC: \"[T]\", from:[addr], master:[master], key:[key]"

	if (T == "ping")
		var/x = 1
		for (var/client/C)	x++
		return x

	else if(T == "players")
		var/n = 0
		for(var/mob/M in world)	if(M.client)	n++
		return n

	else if (T == "status")
		var/list/s = list()
		s["version"] = game_version
		s["mode"] = master_mode
		s["respawn"] = config ? abandon_allowed : 0
		s["host"] = host ? host : null
		s["players"] = list()

		var/n = 0
		for(var/mob/M in world)
			if(M.client)
				s["player[n]"] = M.client.key
				n++
		s["players"] = n

		return list2params(s)

/var/const/
	slot_back = 1
	slot_wear_mask = 2
	slot_handcuffed = 3
	slot_l_hand = 4
	slot_r_hand = 5
	slot_belt = 6
	slot_phone = 7
	slot_ears = 8
	slot_glasses = 9
	slot_wallet = 10
	slot_head = 11

	slot_wear_suit = 13
	slot_w_uniform = 14



	slot_in_backpack = 18

	slot_l_glove = 19
	slot_r_glove = 20
	slot_l_sock  = 21
	slot_r_sock  = 22
	slot_l_shoe  = 23
	slot_r_shoe  = 24
	slot_bottom  = 25
	slot_neck    = 26
	slot_top     = 27
	slot_under   = 28

/mob/living/carbon/human/proc/equip_if_possible(obj/item/weapon/W, slot)
	var/equipped = 0
	if((slot == belt || slot == wallet || slot == phone) && !src.w_uniform)
		del(W)
		return
	switch(slot)
		if(slot_back)
			if(!src.back)
				src.back = W
				equipped = 1
		if(slot_wear_mask)
			if(!src.wear_mask)
				src.wear_mask = W
				equipped = 1
		if(slot_handcuffed)
			if(!src.handcuffed)
				src.handcuffed = W
				equipped = 1
		if(slot_l_hand)
			if(!src.l_hand)
				src.l_hand = W
				equipped = 1
		if(slot_r_hand)
			if(!src.r_hand)
				src.r_hand = W
				equipped = 1
		if(slot_belt)
			if(!src.belt)
				src.belt = W
				equipped = 1
		if(slot_neck)
			if(!src.neck)
				src.neck = W
				equipped = 1
		if(slot_l_glove)
			if(!src.l_glove)
				src.l_glove = W
				equipped = 1
		if(slot_r_glove)
			if(!src.r_glove)
				src.r_glove = W
				equipped = 1
		if(slot_l_sock)
			if(!src.l_sock)
				src.l_sock = W
				equipped = 1
		if(slot_r_sock)
			if(!src.r_sock)
				src.r_sock = W
				equipped = 1
		if(slot_l_shoe)
			if(!src.l_shoe)
				src.l_shoe = W
				equipped = 1
		if(slot_r_shoe)
			if(!src.r_shoe)
				src.r_shoe = W
				equipped = 1
		if(slot_bottom)
			if(!src.trousers)
				src.trousers = W
				equipped = 1
		if(slot_under)
			if(!src.uwear)
				src.uwear = W
				equipped = 1
		if(slot_phone)
			if(!src.phone)
				src.phone = W
				equipped = 1
		if(slot_ears)
			if(!src.ears)
				src.ears = W
				equipped = 1
		if(slot_glasses)
			if(!src.glasses)
				src.glasses = W
				equipped = 1
		if(slot_wallet)
			if(!src.wallet)
				src.wallet = W
				equipped = 1
		if(slot_head)
			if(!src.head)
				src.head = W
				equipped = 1
		if(slot_wear_suit)
			if(!src.wear_suit)
				src.wear_suit = W
				equipped = 1
		if(slot_w_uniform)
			if(!src.w_uniform)
				src.w_uniform = W
				equipped = 1
		if(slot_in_backpack)
			if (src.back && istype(src.back, /obj/item/weapon/storage))
				var/obj/item/weapon/storage/B = src.back
				if(B.contents.len < 7 && W.w_class <= 3)
					W.loc = B
					equipped = 1

	if(equipped)	W.layer = 20
	else			del(W)
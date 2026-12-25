/mob/living/carbon/human/proc/Equip_Rank(rank)
	src << "<CENTER><B>You are a [rank].</B></CENTER>"
	src.mind.assigned_role = rank

	//round special setup
	if((ticker.round_special == "Girl's Academy" && src.gender == MALE) || (ticker.round_special == "Harem" && real_name != ticker.RS_mod \
	&& src.gender == MALE))
		src.gender = FEMALE
		src.h_style = pick(female_hairstyles)
		src.real_name = capitalize(pick(first_names_female) + " " + capitalize(pick(last_names)))
		src.d_size = 0.0
		if(src.zone_sel)
			src.zone_sel.icon_state = "F"
			src.zone_sel.overlays.Cut()
			src.zone_sel.overlays += image("icon" = 'icons/mob/screen1zonesel.dmi', "icon_state" = "chestF")
		if(src.description)	src.description = ""
	else if(ticker.round_special == "Boys' School" && src.gender == FEMALE)
		src.gender = MALE
		src.h_style = pick(male_hairstyles)
		src.real_name = capitalize(pick(first_names_male) + " " + capitalize(pick(last_names)))
		src.b_size = ""
		if(src.description)	src.description = ""
		if(src.zone_sel)
			src.zone_sel.icon_state = "M"
			src.zone_sel.overlays.Cut()
			src.zone_sel.overlays += image("icon" = 'icons/mob/screen1zonesel.dmi', "icon_state" = "chestM")

	//character special setup
	src.character_special()

	//equip clothing
	src.equip_if_possible(new /obj/item/clothing/under/whiteshirt(src), slot_w_uniform)
	src.equip_if_possible(new /obj/item/weapon/storage/wallet(src), slot_wallet)
	src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_l_sock)
	src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_r_sock)
	src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_l_shoe)
	src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_r_shoe)

	if(src.gender == MALE)
		src.equip_if_possible(new /obj/item/clothing/suit/blazer/gakuran(src), slot_wear_suit)
		src.equip_if_possible(new /obj/item/weapon/underwear(src), slot_under)
		src.equip_if_possible(new /obj/item/clothing/bottom/blacktrousers(src), slot_bottom)
		src.equip_if_possible(new /obj/item/weapon/brownbelt(src), slot_belt)
		if(trousers)			trousers.color = "#707070"
	else
		src.equip_if_possible(new /obj/item/clothing/suit/fuku/long(src), slot_wear_suit)
		var/underwear_type = text2path("/obj/item/weapon/underwear/pantsu[pick("","","","/striped","/striped","/striped","/kuro","/cow")]")
		src.equip_if_possible(new underwear_type(src), slot_under)
		src.equip_if_possible(new /obj/item/clothing/bottom/skirt/long(src), slot_bottom)
	if(uwear)	uwear.name += " ([src.real_name])"

	src.equip_if_possible(new /obj/item/weapon/phone(src), slot_phone)
	if(src.phone && src.phone.scard && src.phone.scard.number)
		src.phonenumber = "[copytext(phone.scard.number,1,4)]-[copytext(phone.scard.number,4,7)]-[copytext(phone.scard.number,7)]"


	//personalize wallet & textbook
	if(wallet && istype(wallet,/obj/item/weapon/storage/wallet))
		var/obj/item/weapon/sheet/yen/F = new /obj/item/weapon/sheet/yen(wallet)
		F.amount = (rand(19,21) * rand(2,4)) * rand(13,16)
		new/obj/item/weapon/pen(wallet)
		var/obj/item/weapon/card/C = new/obj/item/weapon/card(wallet)
		if(C)	C.name = "Student Card ([src.real_name])"
	src.equip_if_possible(new /obj/item/weapon/textbook(src), slot_l_hand)
	if(l_hand && istype(l_hand,/obj/item/weapon/textbook))	src.l_hand.name = "Textbook ([src.real_name])"

	src.Equip_Accessory()

	//spawn in one of the available spawns
	var/list/L = list()
	if(ticker.round_special == "Midnight Crew")
		L = dd_text2List(ticker.RS_mod, ";")
		if(src.real_name in L)
			var/obj/item/I = src.wallet
			var/obj/item/I2 = src.phone

			for (var/obj/item/thing in list(wear_suit, neck, w_uniform, l_hand, r_hand, l_shoe, r_shoe, l_sock, r_sock, head, trousers))
				src.drop_from_slot(thing)
				del(thing)
			if(src.real_name == L[1])
				src.equip_if_possible(new /obj/item/clothing/head/cap/scouncil/prez(src), slot_head)
				src.equip_if_possible(new /obj/item/clothing/suit/sgakuran/prez(src), slot_wear_suit)
				src.equip_if_possible(new /obj/item/clothing/bottom/strousers/prez(src), slot_bottom)
			else
				src.equip_if_possible(new /obj/item/clothing/head/cap/scouncil(src), slot_head)
				src.equip_if_possible(new /obj/item/clothing/suit/sgakuran(src), slot_wear_suit)
				src.equip_if_possible(new /obj/item/clothing/bottom/strousers(src), slot_bottom)

			src.equip_if_possible(new /obj/item/clothing/neck/tie(src), slot_neck)
			src.equip_if_possible(new /obj/item/clothing/under/whiteshirt(src), slot_w_uniform)
			src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_l_shoe)
			src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_r_shoe)
			src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_l_sock)
			src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_r_sock)

			if(src.trousers)
				if(I)
					I.loc = src
					I.layer = 20
					src.wallet = I
				if(I2)
					I2.loc = src
					I2.layer = 20
					src.phone = I2


	else if(ticker.round_special == "Yanki High")
		L = dd_text2List(ticker.RS_mod, ";")
		if(src.real_name in L)
			src.stat_POW += rand( 2, 3)
			src.stat_HT  += rand( 2, 3)
			src.stat_HEC += rand(-4,-2)
			src.stat_INT += rand(-4,-2)

			var/obj/item/I = src.wallet

			for (var/obj/item/thing in list(wear_suit, neck, w_uniform, trousers, l_hand, r_hand, l_shoe, r_shoe, l_sock, r_sock))
				src.drop_from_slot(thing)
				del(thing)
			if(src.gender == FEMALE)
				src.equip_if_possible(new /obj/item/clothing/glasses/sun(src), slot_glasses)
				src.equip_if_possible(new /obj/item/clothing/suit/fuku/long(src), slot_wear_suit)
				src.equip_if_possible(new /obj/item/clothing/under/dqntanktop(src), slot_w_uniform)
				src.equip_if_possible(new /obj/item/clothing/bottom/dqnskirt(src), slot_bottom)
			else
				src.equip_if_possible(new /obj/item/clothing/suit/blazer/redjacket(src), slot_wear_suit)
				src.equip_if_possible(new /obj/item/clothing/bottom/jeans(src), slot_bottom)

			src.equip_if_possible(new /obj/item/clothing/mask/cigarette(src), slot_wear_mask)
			src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_l_shoe)
			src.equip_if_possible(new /obj/item/clothing/shoes/black(src), slot_r_shoe)
			src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_l_sock)
			src.equip_if_possible(new /obj/item/weapon/sock/black(src), slot_r_sock)

			if(src.trousers)
				if(src.trousers.l_pock)	new /obj/item/weapon/switchblade(src.trousers.l_pock)
				if(src.trousers.r_pock)	new /obj/item/weapon/storage/cigarettes/warlboro(src.trousers.r_pock)
				if(I)
					I.loc = src
					I.layer = 20
					src.wallet = I
					new/obj/item/weapon/zippo(wallet)

			for(var/A in list("chest","l_hand","r_hand"))
				if(A == "chest" && src.gender == FEMALE) continue
				var/datum/organ/external/E = (organs[A]) ? organs[A] : null
				if(E)	E.bandages += 10

	else if(ticker.round_special == "Pool Episode")
		var/obj/item/I = src.wallet

		for (var/obj/item/thing in list(wear_suit, w_uniform, trousers, l_hand, r_hand, l_shoe, r_shoe, l_sock, r_sock))
			src.drop_from_slot(thing)
			del(thing)

		src.equip_if_possible(new /obj/item/clothing/bottom/swimbriefs(src), slot_bottom)
		if(src.gender == FEMALE)
			src.equip_if_possible(new /obj/item/clothing/under/swimsuit(src), slot_w_uniform)
			src.tucked = 0

		I.loc = src
		I.layer = 20
		src.wallet = I

	if(ticker && ticker.mode && ticker.mode.name == "Distrust" && distrust_spawn.len)
		var/turf/T = pick(distrust_spawn)
		distrust_spawn.Remove(T)
		src.loc = T
		src.sleeping += rand(6,36)
		src.resting = 1
		src.dir = pick(SOUTH,NORTH,EAST,WEST)
		sleeping_mobs += src
		for (var/obj/item/thing in list(src.neck, src.l_hand, src.r_hand))
			src.drop_from_slot(thing)
			del(thing)
		src.equip_if_possible(new/obj/item/clothing/neck/collar(src), slot_neck)

	else if(ticker.round_special == "Midnight Crew" && L.len && (src.real_name in L))
		var/obj/landmark/O = pick(scouncil_spawn)
		scouncil_spawn.Remove(O)
		src.loc = O.loc
		src.dir = O.dir

		var/dat = "<B>You are a Student Council Member.</B><BR>Upon finishing up your weekly meeting, you heard a scream and \
the sound of the school gates being closed. You are now in the midst of a secondary emergency meeting.<BR>The President <B>[L[1]]</B> \
knows best, and as a loyal enforcer it is your duty to protect The Prez and their agenda.<BR>Following orders is fun, and in this situation \
The Prez will likely have a laundry list. You're not afraid to get violent in the face of dissent, for you are only following orders."

		if(src.real_name == L[1])	dat = "<B>You are the Student Council President.</B><BR>Upon finishing up your weekly meeting, you \
heard a scream and the sound of the school gates being closed. You are now in the midst of a secondary emergency meeting.<BR>It is your goal \
to do everything in your extensive power to protect both the public image and the internal civics of JB High in this unprecedented situation."

		src << "[SRED][dat][_S]"
		if(src.mind)
			src.mind.assigned_role = "Student Council [src.real_name == L[1] ? "President" : "Member"]"
			src.mind.store_memory("[dat]<HR>")

	else if(ticker.round_special == "Yanki High" && L.len && (src.real_name in L))

		var/obj/landmark/O = pick(delinqns_spawn)
		delinqns_spawn.Remove(O)
		src.loc = O.loc
		src.dir = O.dir

		var/dat = "<B>You are a Delinquent.</B><BR>Whether it be to socioeconomic factors or just plain predisposition, you have been \
outcasted by pedestrian civilization for your incredibly antisocial behavior.<BR>Instead of letting society break you however, you and your \
fellow rejects decided to break society. You have sworn to seek vengeance on the conformists who compose up the malaise that has wronged \
you, either through violence or intimidation.<BR><B><I>Live fast, hate hard, and die with your sarashi on!</I></B>"

		if(src.mind)	src.mind.assigned_role = "Delinquent"
		spawn(1)
			src << "[SRED][dat][_S]"
			if(src.mind)		src.mind.store_memory("[dat]<HR>")

	else if(ticker.round_special == "Pool Episode" && pooldays_spawn.len && !(src.mind && src.mind.special_role == "Dead Apostle"))
		var/obj/landmark/O = pick(pooldays_spawn)
		pooldays_spawn.Remove(O)
		src.loc = O.loc
		if(istype(O.loc,/turf/unsimulated/floor/pool))
			O.loc.Entered(src)
			if(prob(20))	src.equip_if_possible(new/obj/item/weapon/basketball/beachball(src), slot_l_hand)
		else if(istype(O.loc.loc,/area/school/sauna))
			if(prob(90))		src.equip_if_possible(new/obj/item/clothing/head/towel(src), slot_wear_suit)
			if(prob(10) || src.h_style == "Dakutei")		src.equip_if_possible(new/obj/item/clothing/head/towel(src), slot_head)
		else
			if(prob(90))
				var/t = text2path("/obj/item/weapon/rc/food/drinks/cola/[pick("calpis","calpis","calpis","pukari","pukari","calpis",\
"","bepsi","cclemon","melon","nineup","mitsuya","panta","ramune")]")
				if(ispath(t))	src.equip_if_possible(new t(src), slot_l_hand)

		src.dir = O.dir

	else if(student_spawn.len)
		var/obj/landmark/O = pick(student_spawn)
		if(src.mind && src.mind.special_role == "Dead Apostle")
			var/list/SS_copy = student_spawn.Copy()
			for(var/obj/landmark/O_copy in SS_copy)	if(istype(O_copy.loc.loc,/area/outside))	SS_copy.Remove(O_copy)
			O = pick(SS_copy)
		student_spawn.Remove(O)
		src.loc = O.loc
		src.dir = O.dir
		if(isarea(src.loc.loc))
			if(istype(src.loc.loc, /area/school/classroom))	src.homeroom = src.loc.loc.name
			var/obj/C = locate(/obj/container/classdesk) in src.loc
			if(C && C.name == "desk")	C.name += " ([src.real_name])"
			var/obj/stool/D = locate(/obj/stool/chair) in src.loc
			if(D && !src.buckled)
				src.buckled = D
				D.buckled = src

			if(istype(src.loc.loc, /area/school/classroom))
				spawntext = "classroom"
				if(src.mind && src.mind.assigned_role == "Dead Apostle" && ticker && ticker.round_special == "Pool Episode")
					spawntext = "da_pool"
			else if(istype(src.loc.loc, /area/school/library))		spawntext = "chess"
			else if(istype(src.loc.loc, /area/school/teacher))		spawntext = "detention"
			else if(istype(src.loc.loc, /area/school/computerlab))	spawntext = "computer_lab"
			else if(istype(src.loc.loc, /area/school/janitor))		spawntext = "janitors_closet"
			else if(istype(src.loc.loc, /area/school/lab))			spawntext = "lab"
			else if(istype(src.loc.loc, /area/school/kitchen))		spawntext = "home_ec"
			else if(locate(/obj/vending) in view(1,src.loc))		spawntext = "vend"
			else if(locate(/obj/stool/chair/bench) in src.loc)		spawntext = "bench"

		spawn(2)	if(src)	src.spawntext()
	else	src.loc = locate(33,21,2)

	if(src.loc.loc && istype(src.loc.loc,/area))
		var/area/A = src.loc.loc
		A.Entered(src)


	flick("roundstartB",src.flash)
	return

/mob/living/carbon/human/proc/Equip_Accessory(accessory_msg)
	if(src.gender == MALE && accessory == "Ribbon")	accessory = "Random"

	if(copytext(accessory, 1, 7) == "Tomboy" && src.gender == FEMALE)
		src.h_style = copytext(accessory, 8)
		src.accessory = "Tomboy"
		accessory_msg = "You've always been different from the other girls."

	if(accessory == "Random" && prob(20))
		var/list/accessories = list("Square Glasses","Spiral Glasses","Eyepatch","Sunglasses")

		if(src.gender == FEMALE)	accessories.Add("Ribbon")
		else						accessories.Add("Hachimaki", "Cap","Badass Triangles")
		accessory = pick(accessories)

	if(accessory in list("Square Glasses","Spiral Glasses","Eyepatch"))
		src.disabilities |= 1
		accessory_msg = "You are near-sighted!<BR>Do not let the delinquents take your glasses."

	if(copytext(accessory, 1, 7) == "Ribbon" && src.gender == FEMALE)
		var/col = copytext(accessory, 8)
		if(length(col) != 7)	col = rgb(rand(0,255),rand(0,255),rand(0,255))

		src.equip_if_possible(new /obj/item/clothing/head/ribbon(src), slot_head)
		if(istype(src.head, /obj/item/clothing/head/ribbon))	src.head.color = col

	switch(accessory)
		if("Square Glasses")	src.equip_if_possible(new /obj/item/clothing/glasses/nerd(src), slot_glasses)
		if("Spiral Glasses")	src.equip_if_possible(new /obj/item/clothing/glasses/spiral(src), slot_glasses)
		if("Eyepatch")			src.equip_if_possible(new /obj/item/clothing/glasses/eyepatch(src), slot_glasses)
		if("Sunglasses")
			src.equip_if_possible(new /obj/item/clothing/glasses/sun(src), slot_glasses)
			accessory_msg = "You wear your sunglasses at night."
		if("Badass Triangles")
			src.equip_if_possible(new /obj/item/clothing/glasses/sun/badass(src), slot_glasses)
			accessory_msg = "You wear your sunglasses at night."
		if("Hachimaki")
			src.equip_if_possible(new /obj/item/clothing/head/headband(src), slot_head)
			accessory_msg = "BANZAI!<BR>You stole this from the Student Council Room."
		if("Cap")
			src.equip_if_possible(new /obj/item/clothing/head/cap(src), slot_head)
			accessory_msg = "HI-YAH!<BR>You wear your vintage cap loud and proud."
		if("Random")			src.accessory = "None"

	if(accessory_msg)	src << "[SRED]<CENTER><I>[accessory_msg]</I></CENTER>[_S]"
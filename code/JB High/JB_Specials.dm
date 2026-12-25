var/list/round_aspects = list("Rainy Day","Cold Winter","Still Water","Boys' School","Girl's Academy","Panty Raid","Freezer Jesus",\
"Realism","Killing Game","Trauma Center","Tragic Yuri","Harem","Midnight Crew","Shounen High","Yanki High","Deflowering","Suicide Club",\
"Bad Blood","Pool Episode","none")

var/list/male_hairstyles = list("Kameda","Shinji","Takumi","Makoto","Eroge Protag","Yuusuke","SZ","Pencilhead","God","Fuminori","Kazuma",\
"Villain","Hikki","Kaiji","Reon","Dakutei","Vurovu","Ramone","Yagami","Hajime","Takuro","Kaworu","Gurifisu","Kenji","Ataru","Yabuki",\
"Keiichi","Kamille","Kensuke","Toji","Onimaru","Kurosaki","Evans","Quattro","Wakame","Gou","Igano","Shion","Sasuke","Nanao","Len",\
"Kumagawa","Gourry","Crona","Battler","Araragi","Alucard","Touchdown","Strife","Neku","Hiei","Wheeler","Yoshiya","Kakyoin","Tatsuya","Togami",\
"Kanon","Ash","Fushiguro","Soma")

var/list/female_hairstyles = list("Vaski","Osaka","Sayaka","Heroine","Teto","Lain","Madotsuki","Konata","tohsaka","Sakura","Mima","Sora",\
"Marisa","Tomoko","Hime","Kujikawa","Sion","Aruku","Jessica","Monoko","Celestia","Chiaki","Rika","Dandere","Grelle","Carmen","Mion",\
"Makima","Chiraka","Asa","Miku","Asuka","Dokuro","Rei","Okami","Kaoru","Ritsuko","Misato","Neru","Kali","Yukari","Sadako","Maya",\
"Akemi","Alice","Shizuku","Saber","Rin","Mio","Akari","Erika","Sochie","Despair Girl","Bunnygirl","Emi","Shizune","Tezuka","Misha","Lilly",\
"Natsuhi","Usagi","Monaca","Sill","Knox","Kagura","Toko","Shannon","Fuura","Pekoyama","Tomo")

/datum/controller/gameticker/proc/pick_round_special()
	var/list/potential_players = list()
	var/list/candidates = list()		// keep empty

	for(var/mob/new_player/player in world)	if(player.ready)	potential_players.Add(player)

	if(!round_special)	round_special = round_aspects[rand(1,round_aspects.len)]

	switch(round_special)
		if("Harem")
			for(var/mob/new_player/P in potential_players)	if(P.preferences && P.preferences.gender == MALE)	candidates.Add(P)

			if(candidates.len >= 1)
				var/mob/new_player/NP = pick(candidates)
				RS_mod = NP.preferences.real_name
			else	round_special = "none"

		if("Midnight Crew")
			potential_players = shuffle(potential_players)
			for(var/mob/new_player/P in potential_players)
				if(!P.preferences)	continue
				candidates.Add(P.preferences.real_name)
				if(candidates.len >= 4) break

			if(candidates.len >= 4) RS_mod = dd_list2text(candidates, ";")
			else	round_special = "none"

		if("Yanki High")
			potential_players = shuffle(potential_players)
			for(var/mob/new_player/P in potential_players)
				if(!P.preferences)	continue
				candidates.Add(P.preferences.real_name)
				if(candidates.len >= 3) break

			if(candidates.len >= 3) RS_mod = dd_list2text(candidates, ";")
			else	round_special = "none"

		if("Deflowering")
			for(var/mob/new_player/P in potential_players)	if(P.preferences && P.preferences.gender == FEMALE)	candidates.Add(P)

			if(candidates.len >= 1)
				var/mob/new_player/NP = pick(candidates)
				RS_mod = NP.preferences.real_name
			else	round_special = "none"

		if("Realism")
			for(var/mob/new_player/P in potential_players)	candidates.Add(P)

			if(candidates.len >= 1)
				var/mob/new_player/NP = pick(candidates)
				RS_mod = NP.preferences.real_name
			else	round_special = "none"

		if("Suicide Club")
			potential_players = shuffle(potential_players)
			for(var/mob/new_player/P in potential_players)
				if(!P.preferences)	continue
				candidates.Add(P.preferences.real_name)
				if(candidates.len >= 4) break

			if(candidates.len >= 4) RS_mod = dd_list2text(candidates, ";")
			else	round_special = "none"

		if("Bad Blood")
			if(potential_players.len <= 1)	round_special = "none"

		if("Pool Episode")
			for(var/turf/unsimulated/floor/pool/P in world)	if(istype(P.loc,/area/outside) && prob(8))	new/obj/landmark/start/pooldays(P)


/datum/controller/gameticker/proc/round_special()
	var/message = "It's a warm and quiet afternoon at JB High."
	switch(round_special)
		if("Rainy Day")
			message = "Dark clouds have overtaken the skies surrounding JB High. Thunder is heard from a distance."
			var/icon/I = new('icons/effects/tile_effects.dmi',"rain")
			for(var/area/outside/A in world)	A.underlays += I
		if("Cold Winter")
			message = "Heavy snow falls on JB High. During nights like these, it's advised to stay indoors."
			RS_mod = "lightsnow"
			var/icon/I = new('icons/effects/tile_effects.dmi',RS_mod)
			for(var/area/outside/A in world)	A.underlays += I
		if("Still Water")
			message = "A saboteur has interfered with the cellar's pipes!"
			for(var/obj/sink/S in world)	S.reagents.clear_reagents()
		if("Boys' School")
			message = "Welcome to JB Boys' High School."						//jobprocs.dm
			for(var/mob/living/carbon/human/H in world)
				H.update_body()
				H.update_clothing()
		if("Girl's Academy")
			message = "JB High has always been a prestigious girl's academy."	//jobprocs.dm
			for(var/mob/living/carbon/human/H in world)
				H.update_body()
				H.update_clothing()
		if("Panty Raid")
			message = "A pervert has attacked the Girls' locker room during Gym class!"
			var/list/L  = list()
			var/list/L2 = list()
			var/obj/closet/picked_closet
			for(var/obj/closet/C in world)	if(!istype(C,/obj/closet/gym))	L.Add(C)
			if(L.len)	picked_closet = pick(L)

			for(var/mob/living/carbon/human/H in world)
				if(H.gender == FEMALE)
					if(H.uwear)
						var/obj/item/I = H.uwear
						H.drop_from_slot(I)
						if(picked_closet)	I.loc = picked_closet
						else				del(I)
					H.update_clothing()
				else	L2.Add(H)

			if(L2.len && picked_closet)
				var/mob/H = pick(L2)
				var/X = picked_closet.loc.loc.name
				if(istype(picked_closet.loc.loc, /area/outside))	X = (picked_closet.z == 4) ? "the Rooftop" : "the Courtyard"
				var/B = "<B>You are The Pervert!</B><BR>You managed to pull off the perfect heist during Gym class; \
seizing all the panties you found, you stashed them in <B>a [picked_closet.name]</B> in <B>[X]</B>.<BR>Now that the rush has died down, you \
need to figure out what to do with all this underwear, or how to even get them out of the school without anybody noticing."
				if(H.mind)	H.mind.assigned_role = "Pervert"
				spawn(1)
					H << "[SSEX][B][_S]"
					if(H.mind)	H.mind.store_memory("[B]<HR>")
		if("Freezer Jesus")
			for(var/obj/machinery/door/unpowered/freezer/D in world)	D.lock_chance = 100
		if("Realism")
			message = "The Esper forgot to change everyone's hair colour."
			for(var/mob/living/carbon/human/H in world)
				H.h_color = pick("#000000","#643200","#966400","#321E00","#1E0A00")
				H.update_clothing() //HAIR = CLOTHING

				if(H.real_name == RS_mod)
					RS_mod = ""

					var/B = "<B>You are The Esper.</B><BR>Your unnatural inception cursed you with <B>ESP</B>, a heightened awareness of the \
inner workings of <B>REALITY</B>. This has dangerously augmented the potency of your brain, which continuously drains your body's vitality to \
power its hyper-psychic activity. Due to your frailty, you now find yourself being used as a pawn by JB High's higher-ups. Although you \
have sworn to use your powers for good, you have always been a little erratic."

					H.verbs += /mob/living/carbon/human/proc/esper_magic
					H.stat_POW = rand(1,2)
					H.stat_HEC = rand(1,5)
					H.stat_INT = rand(20,80)
					H.stat_STA = rand(1,3)
					H.stat_HT  = rand(1,4)
					if(H.mind)	H.mind.assigned_role = "Esper"
					spawn(1)
						if(H)
							H << "[SGRE][B][_S]"
							if(H.mind)	H.mind.store_memory("[B]<HR>")

				for(var/obj/dna_holder/D in H.absorbed_dna)
					if(D.name != H.real_name)	continue
					D.h_col = H.h_color
					break

		if("Killing Game")
			blood_icon_file = 'icons/effects/blood_pink.dmi'
			for(var/obj/decal/cleanable/blood/B in world)	B.icon = blood_icon_file
		if("Trauma Center")
			for(var/obj/container/searchable_boxes/B in world)	if(istype(B.loc.loc,/area/school/nurse))	B.contents.Cut()
		if("Tragic Yuri")
			message = "A fiery tension is rising between the girls at JB High."
		if("Harem")
			message = "[RS_mod] accidentally enrolled himself into a girl's academy."
			for(var/mob/living/carbon/human/H in world)
				H.update_body()
				H.update_clothing()
/*
		if("Birthday Bash")
			for(var/obj/table/woodentable/T in world)
				if(T.icon_state == "cafeteriatable" && istype(T.loc.loc,/area/school/cafeteria))
					var/food_type = prob(80) ? text2path("/obj/item/weapon/rc/food/snacks/[pick("onigiri","meiji","kitkat","senbei")]") \
: text2path("/obj/item/weapon/rc/food/drinks/cola/[pick("","bepsi","calpis","dkpepper","pukari","ramune","panta","mitsuya","")]")
					if(ispath(food_type))	new food_type(T.loc)
			message = "[RS_mod] celebrates their birthday in a rather unfortunate afternoon."
*/
		if("Midnight Crew")
			message = "A special meeting between the top students has been interrupted."
		if("Shounen High")
			message = "Everyone's guts and bravery are amplified hotter than the sun!<BR>THE JB STUDENTS' DREAMS BURST FORTH!"
			spawn(10)
				for(var/mob/living/carbon/human/H in world)
					var/multiplier = (H.gender == MALE) ? 1.5 : 1.15
					multiplier += (H.stat_HT / 10)
					H.stat_POW = floor(H.stat_POW*multiplier)
					H.stat_HEC = floor(H.stat_HEC*multiplier)
					H.stat_STA = floor(H.stat_STA*multiplier)
					H.stat_HT  = floor(H.stat_HT *(multiplier*1.25))
					H.update_energy(5000)
		if("Yanki High")
			message = "Certain bad attitudes have infested your school."
		if("Deflowering")
			for(var/mob/living/carbon/human/H in world)
				if(H.gender != MALE)
					if(H.real_name == RS_mod && H.mind)	H.mind.assigned_role = "Intact"
					continue
				spawn(10)
					var/dat = "<B>Rumor has it...</B><BR>Word has been circulating amongst the male students of JB High that \
[chaticon(mob_get(RS_mod))] is maybe the last girl in the school with her purity still intact.<BR>Naturally, all the guys have heard of this, \
and getting with her could very easily make you <B><U>The King of JB High</U></B>.<BR><BR><B><I>Will you be the first and only?</I></B>"
					H << "[SSEX][dat][_S]"
					if(H.mind)	H.mind.store_memory("[dat]<HR>")

		if("Suicide Club")
			var/list/L = dd_text2List(ticker.RS_mod, ";")
			var/list/L2 = list()
			if(L.len == 4)
				for(var/mob/living/carbon/human/H in world)
					if((H.real_name in L) && H.mind)
						H.mind.assigned_role = (H.real_name == L[4]) ? "Target" : "Suicide Club"
						if(H.real_name == L[4])	ticker.RS_mod = H.real_name
						else					L2.Add(chaticon(H))

			for(var/datum/mind/M in minds)
				if(M.assigned_role == "Suicide Club")
					var/mob/X = mob_get(ticker.RS_mod)
					var/list/L3 = L2.Copy()
					L3.Remove(chaticon(M.current))
					var/dat = "<B>You are a member of the Suicide Club.</B><BR>You've sworn an oath to ensure [chaticon(X)] faces justice for \
what [he(X)]'s done. However, <B><I>you and your fellow club members are forbidden from directly harming [him(X)] in any physical \
manner.</I></B><BR>You wouldn't dare even touch such a pathetic excuse for a human being. Instead, you will see to it that [he(X)] dies \
through whatever indirect means are necessary. Be it suicide, lynching, or any other method the Club decides will make JB High a better place.\
<BR><B>Your fellow Clubmates are:</B>[_S] [english_list(L3)][SRED].[_S]"
					spawn(10)
						M.current << "[SRED][dat][_S]"
						M.store_memory("[dat]<HR>")
						M.hate = X.real_name
					suicide_club_icons_added(M)
				else continue

		if("Bad Blood")
			message = "JB High is overtaken by a hostility thick enough to be cut with a blade."

			var/list/L = list()
			for(var/mob/living/carbon/human/H in world)	L.Add(H.real_name)

			for(var/datum/mind/M in minds)
				if(!M.hate && L.len)
					var/list/L2 = L.Copy()
					L2.Remove(M.current.real_name)
					var/A = pick(L2)
					L.Remove(A)
					M.hate = A

			for(var/datum/mind/M in minds)
				hate_icons_added(M)
				spawn(10)
					var/mob/X = mob_get(M.hate)
					var/dat = "<B>Now it's personal.</B><BR>[chaticon(X)] is the bane of your existence, a thorn in your side that you can't \
seem to remove. They are everything you despise - whether it be their arrogance, their privilege, or the fact they seem utterly oblivious to \
the pain they've inflicted upon you.<BR>Every time you see their face, it sets your teeth on edge and fills you with burning resentment. Stop \
at nothing to see them humbled, broken, and groveling at your feet."
					if(X.mind && X.mind.hate == M.current.real_name) dat = "<B>Now it's personal.</B><BR>The animosity between you and \
[chaticon(X)] is all-consuming. And, for whatever reason, you both share a visceral loathing for one another that transcends all logic and \
rationale.<BR>You are locked in a never-ending cycle of retaliation and violence. There can be no reconciliation, no compromise - only the \
desire to see the other broken and humiliated. This is a war you two will fight to the bitter end."
					M.current << "[SRED][dat][_S]"
					M.store_memory("[dat]<HR>")

		if("Pool Episode")
			mode.teacher_name = pick(first_names_male)
			message = "[mode.teacher_name]-Sensei opened the pool for recreational summer use."
			for(var/obj/item/clothing/shoes/S in world)		del(S)

		if("none")
			for(var/obj/decal/teachers_body/TB in world)	del(TB)
			for(var/obj/decal/cleanable/blood/B in world)	del(B)

	world << "<HR><CENTER><H2 style=\"color:#8B008B;\">[message]</H2></CENTER>"
	world << "<HR>"

	for(var/mob/M in world)	if(M.mind)	M.mind.store_memory("[message]<HR>")

var/list/character_aspects = list("None","FIGHTER","SPORTS PLAYER","SECOND WIND","MACHO MACHO MAN","AXERMAN","BATTER","KENDO CLUB",\
"NARCOLEPSY")

/mob/living/carbon/human/proc/character_special()
	var/list/candidates = character_aspects.Copy()
	candidates.Add("AXERMAN","BATTER","KENDO CLUB")
	if(src.gender == FEMALE || ticker.round_special == "Girl's Academy")	candidates.Remove("MACHO MACHO MAN")
	if(ticker && ticker.round_special == "Shounen High")
		for(var/A in candidates)	if(A in list("AXERMAN","BATTER","KENDO CLUB"))	candidates.Remove(A)

	src.special = candidates[rand(1,candidates.len)]
	var/specialdesc = ""
	switch(src.special)
		if("FIGHTER")
			specialdesc = "Your [pick("karate","sumo","bokken","aikido","jiu-jitsu")] experience grants you more <B>Power</B>."
			src.stat_alt("POW", 2)
		if("SPORTS PLAYER")
			specialdesc = "You have greater <B>Hand-Eye Coordination</B> from playing [pick("baseball","basketball")]."
			src.stat_alt("HEC", 2)
		if("SECOND WIND")
			specialdesc = "Your experience in [pick("running track","swimming")] improves your <B>Staying Power</B>."
			src.stat_alt("STA", 2)
		if("MACHO MACHO MAN")
			specialdesc = "Deformity or luck? You produce more <B>Hormonal Testosterone</B> than normal."
			src.stat_alt("HT", 2)
		if("AXERMAN")	specialdesc = "You're naturally proficient at handling CUTTING OBJECTS."
		if("BATTER")	specialdesc = "You were the best batter in the Baseball Club, and find it easier to swing BLUNT WEAPONS."
		if("KENDO CLUB")	specialdesc = "Being a part of the Kendo Club, you find it easier to swing BLADES."
		if("NARCOLEPSY")	specialdesc = "You enjoy sporadic fits of NARCOLEPSY."
		if("None")			specialdesc = "You never stood out much from the others. After all, the nail that sticks out..."
	src << "<CENTER>[SBLU]<B>Character Special:</B> [special][_S]</CENTER>"
	src << "<CENTER><FONT COLOR=#008000>[specialdesc]</FONT></CENTER>"
	if(src.mind)	src.mind.store_memory("[specialdesc]<HR>")

/datum/controller/gameticker/proc/suicide_club_icons_added(datum/mind/N)
	for(var/datum/mind/M in minds)
		if(M.assigned_role == "Suicide Club" && M != N)
			if(M.current && M.current.client)	M.current.client.images += image('icons/mob/mob.dmi', N.current, "suicideclub")
			if(N.current && N.current.client)	N.current.client.images += image('icons/mob/mob.dmi', M.current, "suicideclub")

/datum/controller/gameticker/proc/hate_icons_added(datum/mind/N)
	for(var/datum/mind/M in minds)
		if(!M.current || !N.current || !N.hate)	continue
		var/image/I = image('icons/mob/mob.dmi', M.current, "hate")
		I.name = "hate"
		if(M.current.real_name == N.hate && N.current.client)	N.current.client.images += I

/mob/Login()
	..()
	if(src.mind && ticker)
		if(ticker.round_special == "Suicide Club" && src.mind.assigned_role == "Suicide Club")	ticker.suicide_club_icons_added(src.mind)
		else if(ticker.round_special == "Bad Blood" && src.mind.hate)							ticker.hate_icons_added(src.mind)
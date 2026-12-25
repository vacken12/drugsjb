var/list/makeable_potions = list("Power-Up","Cerebrium","Durakine","Synth. T.","Adrenochrome","Green Element",\
"T-Toxin","Chloral Hydrate","Hyperlactine","Agent Orange","Anticognitic","Asthenol","Synth. E.","Xylene")
var/list/chemical_reactions = list()

var/list/element_descriptions = list("metal","alkaline","nonmetal","alloy","lanthanide","polymer","plastic","acid")
var/list/elements_temp_list = list("A","B","C","D","E","F","G","H") //for chemical descriptions
var/list/effects = list("None","Heal","Stammering","Twitching","None","Damaged Eyes","Shaky Vision","Addicted","High","None")

world/New()
	..()
	for(var/string in makeable_potions)
		while(chemical_reactions[string] == null) //no duplicate recipes
			var/list/chemicals = list("A","B","C","D","E","F","G","H")
			var/list/temp_string = list()
			var/new_potion_recipe = ""

			var/element_1 = pick(chemicals)
			temp_string.Add(element_1)
			chemicals.Remove(element_1)
			var/element_2 = pick(chemicals)
			temp_string.Add(element_2)
			chemicals.Remove(element_2)
			var/element_3 = pick(chemicals)
			temp_string.Add(element_3)
			temp_string = sortList(temp_string)

			for(var/A in temp_string)	new_potion_recipe += A
			chemical_reactions[string] = new_potion_recipe

			//identical recipes
			for(var/string2 in makeable_potions)
				if(string != string2 && chemical_reactions[string] == chemical_reactions[string2])
					chemical_reactions[string] = null
					break

	//chemical descriptions
	var/list/elements_temp_list_2 = list()
	while(elements_temp_list.len)
		var/Pick = pick(elements_temp_list)
		elements_temp_list_2.Add(Pick)
		elements_temp_list.Remove(Pick)
	elements_temp_list.Add(elements_temp_list_2)
	effects = shuffle(effects)

	for(var/obj/item/weapon/rc/glass/flask/FL in world)	FL.update_desc()

/obj/mix_flask
	name = "mixture flask"
	desc = "Weird science -- not what teacher said to do."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "MIX_0_0" //MIX_[liquid in flask?]_[transferrer?]
	anchored = 1.0
	density = 1
	var/list/elements = list()
	var/obj/item/transfer_to_flask

/obj/mix_flask/proc/update_icon()
	icon_state = "MIX_[elements.len ? "1" : "0"]_[transfer_to_flask ? "1" : "0"]"

/obj/mix_flask/attackby(var/obj/item/weapon/O as obj, var/mob/user as mob)
	if (istype(O,/obj/item/weapon/rc/dropper))
		var/obj/item/weapon/rc/dropper/D = O
		if(D.filled)
			if(elements.len >= 3)
				user << "[SRED]It's already full![_S]"
				return
			if		(D.reagents.has_reagent("element_a"))	elements.Add("A")
			else if	(D.reagents.has_reagent("element_b"))	elements.Add("B")
			else if	(D.reagents.has_reagent("element_c"))	elements.Add("C")
			else if	(D.reagents.has_reagent("element_d"))	elements.Add("D")
			else if	(D.reagents.has_reagent("element_e"))	elements.Add("E")
			else if	(D.reagents.has_reagent("element_f"))	elements.Add("F")
			else if	(D.reagents.has_reagent("element_g"))	elements.Add("G")
			else if	(D.reagents.has_reagent("element_h"))	elements.Add("H")
			else
				for(var/datum/reagent/A in D.reagents.reagent_list)
					elements.Add(A.name)
					break
			D.reagents.clear_reagents()

			user << "[SBLU]You transfer the solution into [src].[_S]"
			D.filled = 0
			D.icon_state = "dropper[D.filled]"
			update_icon()
		else user << "[SRED]You can't find a way to get [D] in there.[_S]"
	else if (istype(O,/obj/item/weapon/rc/) && O.reagents)
		if(transfer_to_flask)
			user << "[SRED]There's already a [transfer_to_flask] there.[_S]"
			return
		if(O.reagents.total_volume)	user << "[SMAG]I need to empty it first.[_S]"
		else
			user.u_equip(O)
			if (user.client)	user.client.screen -= O
			if (O)
				O.loc = src
				O.layer = initial(O.layer)
				transfer_to_flask = O
				user << "[SBLU]You put [O] under \the [src]'s beak.[_S]"
				update_icon()
	else
		..()

/obj/mix_flask/attack_hand(mob/user as mob)
	if(user.a_intent == "help")
		if(elements.len <= 1)
			user <<"[SRED]There is nothing to mix.[_S]"
			return

		if(!transfer_to_flask)
			user <<"[SMAG]I should get a recipient for the mixture first.[_S]"
			return

		var/list/temp_list = sortList(elements)
		var/list/temp_string = ""
		for(var/element_letter in temp_list)	temp_string += element_letter

		var/image/I = image(icon,"MIX_BURN")
		overlays += I
		user << "[SGRN]You heat up the flask and mix the reagents...[_S]"
		sleep(20)
		overlays -= I
		for(var/A in chemical_reactions)
			if(chemical_reactions[A] != temp_string)	continue
			else
				elements.RemoveAll(elements)
				update_icon()
				if (transfer_to_flask)
					switch(A)
						if("T-Toxin")		transfer_to_flask.reagents.add_reagent("pacid", 15)
						if("Chloral Hydrate")	transfer_to_flask.reagents.add_reagent("knockout_potion", 15)
						if("Green Element")	transfer_to_flask.reagents.add_reagent("green_element", 15)
						if("Hyperlactine")	transfer_to_flask.reagents.add_reagent("breast_growth", 15)

						if("Power-Up")		transfer_to_flask.reagents.add_reagent("pow_up", 15)
						if("Cerebrium")		transfer_to_flask.reagents.add_reagent("int_up", 15)
						if("Durakine")		transfer_to_flask.reagents.add_reagent("sta_up", 15)
						if("Synth. T.")		transfer_to_flask.reagents.add_reagent("ht_up", 15)
						if("Adrenochrome")	transfer_to_flask.reagents.add_reagent("hec_up", 15)

						if("Agent Orange")	transfer_to_flask.reagents.add_reagent("pow_down", 15)
						if("Anticognitic")	transfer_to_flask.reagents.add_reagent("int_down", 15)
						if("Asthenol")		transfer_to_flask.reagents.add_reagent("sta_down", 15)
						if("Synth. E.")		transfer_to_flask.reagents.add_reagent("ht_down", 15)
						if("Xylene")		transfer_to_flask.reagents.add_reagent("hec_down", 15)
				return
		user << "[SRED]<I>Your mixture was wrong!!!</I>[_S]"
		elements.RemoveAll(elements)
		update_icon()
		chemistry_fail(user)
	else //take off beaker
		if(transfer_to_flask)
			if(locate(image(icon,"MIX_BURN")) in overlays)
				user << "[SRED]Not while the solution is bubbling![_S]"
				return
			user << "[SBLU]You take out [transfer_to_flask].[_S]"
			transfer_to_flask.loc = src.loc
			transfer_to_flask = null
			update_icon()
		else
			user << "[SBLU]There is nothing to take.[_S]"

/obj/mix_flask/proc/chemistry_fail(var/mob/living/carbon/M)
	var/random_effect = rand(1,10)

	switch(random_effect)
		if(1) //Damaging Explosion
			for(var/turf/T in range(rand(1,2),src))
				var/dist = get_dist(src,T)
				var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=5)
				spawn(dist)
					T.overlays+=I
					spawn(dist+6)	T.overlays-=I
			src.visible_message("[SRED]<B>The mixture violently blows up in [chaticon(M)]'s face!</B>[_S]")
			playsound(M.loc, 'sound/jbsounds/boom1.ogg', 60, 0)

			var/damage = max(0,rand(15,30) - (rand(1,M.get_stat("INT"))**(rand(90,120)/100)))
			M.burn_skin(damage)
			M.fireloss += damage
			M.Weaken(damage)
			M.updatehealth()
			flick("flash",M.flash)
		if(2) //Basement TP
			M.paralysis += rand(10,20)
			M.sleeping  += rand(10,20)
			playsound(M.loc, "slam", 60, 0)
			spawn(10)
				var/list/cellar_tiles = list()
				var/datum/effects/system/spark_spread/s = new /datum/effects/system/spark_spread
				s.set_up(3, 1, src)
				s.start()
				M.visible_message("[SRED]<B>The mixture mysteriously envelops [chaticon(M)]!</B>[_S]")
				for(var/turf/unsimulated/floor/cellar/C in world)
					if(prob(99))				continue
					cellar_tiles += C
					if(cellar_tiles.len >= 20)	break
				if(cellar_tiles.len)	M.loc = pick(cellar_tiles)
		if(3) //Vertigo
			for(var/turf/T in range(1,src))
				var/dist = get_dist(src,T)
				var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=5)
				spawn(dist)
					T.overlays+=I
					spawn(dist+6)	T.overlays-=I

			M.sleeping += 5
			M.paralysis += 10
			M.make_dizzy(rand(140,230))
			M.make_jittery(rand(160,210))
			playsound(M.loc, 'sound/jbsounds/boom1.ogg', 60, 0)
			src.visible_message("[SRED]<B>The explosion knocks [M] out!</B>[_S]")
		if(4) // Quakes
			playsound(src.loc, 'sound/jbsounds/earthquake.ogg', 90, 0)
			for(var/mob/living/carbon/human/H in view(src))
				H << "[SRED]<B>The room begins to shake violently!!!</B>[_S]"
				for(var/C=100, C>0, C--)
					spawn(C)
						H.Weaken(rand(1,3))
						if(H.client)
							H.client.pixel_x = rand(-C,C)
							H.client.pixel_y = rand(-C,C)
						if(prob(10))
							var/organ = H.organs[ran_zone("head")]
							if (istype(organ, /datum/organ/external))
								var/datum/organ/external/temp = organ
								temp.take_damage(rand(1,6), 0)
								H << "[SRED]You hit your head on the floor![_S]"
								if(prob(20))
									H.paralysis += 4
									playsound(H.loc, "slam", 60, 0)
							H.UpdateDamageIcon()
							H.updatehealth()
				spawn(101)
					if(H.client)
						H.client.pixel_x = 0
						H.client.pixel_y = 0
		if(5) // Plain knockout
			M.visible_message("[SRED][chaticon(M)] loses stability of [his(M)] legs, falling to the floor.[_S]","<B>You feel terrible.</B>")
			playsound(src.loc, "slam", 60, 0)
			M.paralysis += 2**(rand(30,50)/10)
		if(6) // Explosion throw
			for(var/turf/T in range(2,src))
				var/dist = get_dist(src,T)
				var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=5)
				spawn(dist)
					T.overlays+=I
					spawn(dist+6)	T.overlays-=I
			playsound(M.loc, 'sound/jbsounds/boom1.ogg', 60, 0)

			var/list/throw_at_turfs = list()
			for(var/turf/T in view(10,M))
				if(get_dist(M,T) > 4 && T.density && T.y == M.y)	throw_at_turfs += T
			if(throw_at_turfs.len)
				M.Weaken(6)
				M.throw_at(pick(throw_at_turfs),16,3)
				M.visible_message("[SRED][chaticon(M)] gets sent flying from the explosion![_S]")
		if(7) // Shock
			var/icon/I = new/icon(M.icon, M.icon_state)
			I.Blend(new /icon('icons/effects/blood.dmi', "thisisfuckingstupid"),ICON_ADD)
			I.Blend(new /icon('icons/obj/JB_objs.dmi', "shock"),ICON_MULTIPLY)
			I.Blend(new /icon(M.icon, M.icon_state),ICON_UNDERLAY)
			flick(I,M)
			M.make_jittery(150)
			M.fireloss += max(0,rand(10,35) - (rand(1,M.get_stat("INT"))**(rand(50,100)/100)))
			M.stuttering += rand(80,100)
			M.updatehealth()
			playsound(M.loc, 'sound/jbsounds/zap1.ogg', 60, 0)
			M.visible_message("<FONT COLOR=#FFFF00>[chaticon(M)] gets zapped by the mixture!</FONT>")
		if(8) //Stat drains
			var/ends_in = rand(1200,2400)
			for(var/A in stats)	M.stat_alt(A, rand(-6,-1), ends_in)
			playsound(src.loc, "slam", 60, 0)
			M.paralysis += rand(10,30)
			M << "[SRED]You are knocked into a terrible coma![_S]"
			spawn(ends_in)	M << "[SGRN]You start feeling better.[_S]"
		if(9) //DEHUMANIZE YOURSELF AND FACE TO BLOODSHED.
			playsound(M.loc, "slam", 60, 0)
			M.DEHUMANIZE_YOURSELF()
		if(10) // Freezer TP
			M.paralysis += rand(10,20)
			M.sleeping  += rand(10,20)
			playsound(M.loc, "slam", 60, 0)

			spawn(10)
				var/list/freezer_tiles = list()
				var/datum/effects/system/spark_spread/s = new /datum/effects/system/spark_spread
				s.set_up(3, 1, M)
				s.start()
				M.visible_message("[SRED]<B>The mixture mysteriously envelops [M]!</B>[_S]")
				for(var/turf/unsimulated/floor/freezer/C in world)
					if(prob(80))				continue
					freezer_tiles += C
					if(freezer_tiles.len >= 4)	break
				if(freezer_tiles.len)	M.loc = pick(freezer_tiles)

/obj/item/weapon/rc/glass/flask
	name = "erlenmeyer flask"
	icon_state = "flask"
	item_state = "flask"
	w_class = 3.0
	amount_per_transfer_from_this = 5
	reagent_size_initial = 25
	flags = FPRINT | OPENCONTAINER

	proc/update_desc()
		if(reagents.total_volume)
			var/last_letter = copytext(name,-1)
			desc = "[name] is well-known as \an [element_descriptions[elements_temp_list.Find(last_letter)]]."

/obj/item/weapon/rc/glass/flask/a
	name = "Element A"
	New()
		..()
		reagents.add_reagent("element_a", 25)

/obj/item/weapon/rc/glass/flask/b
	name = "Element B"
	New()
		..()
		reagents.add_reagent("element_b", 25)

/obj/item/weapon/rc/glass/flask/c
	name = "Element C"
	New()
		..()
		reagents.add_reagent("element_c", 25)

/obj/item/weapon/rc/glass/flask/d
	name = "Element D"
	New()
		..()
		reagents.add_reagent("element_d", 25)

/obj/item/weapon/rc/glass/flask/e
	name = "Element E"
	New()
		..()
		reagents.add_reagent("element_e", 25)

/obj/item/weapon/rc/glass/flask/f
	name = "Element F"
	New()
		..()
		reagents.add_reagent("element_f", 25)

/obj/item/weapon/rc/glass/flask/g
	name = "Element G"
	New()
		..()
		reagents.add_reagent("element_g", 25)

/obj/item/weapon/rc/glass/flask/h
	name = "Element H"
	New()
		..()
		reagents.add_reagent("element_h", 25)
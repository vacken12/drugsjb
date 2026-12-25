#define TOUCH 1
#define INGEST 2


datum
	reagents
		var/list/reagent_list = new/list()
		var/total_volume = 0
		var/maximum_volume = 100
		var/atom/my_atom = null

		New(maximum=100)
			maximum_volume = maximum

		proc

			remove_any(var/amount=1)
				var/total_transfered = 0
				var/current_list_element = 1

				current_list_element = rand(1,reagent_list.len)

				while(total_transfered != amount)
					if(total_transfered >= amount) break
					if(total_volume <= 0 || !reagent_list.len) break

					if(current_list_element > reagent_list.len) current_list_element = 1
					var/datum/reagent/current_reagent = reagent_list[current_list_element]

					src.remove_reagent(current_reagent.id, 1)

					current_list_element++
					total_transfered++
					src.update_total()

				handle_reactions()
				return total_transfered

			get_master_reagent_name()
				var/the_name = null
				var/the_volume = 0
				for(var/datum/reagent/A in reagent_list)
					if(A.volume > the_volume)
						the_volume = A.volume
						the_name = A.name

				return the_name

			trans_to(var/obj/target, var/amount=1, var/multiplier=1)
				var/total_transfered = 0
				var/current_list_element = 1
				var/datum/reagents/R = target.reagents

				current_list_element = rand(1,reagent_list.len)
				while(total_transfered != amount)
					if(total_transfered >= amount) break
					if(total_volume <= 0 || !reagent_list.len) break
					if(R.total_volume >= R.maximum_volume) break

					if(current_list_element > reagent_list.len) current_list_element = 1
					var/datum/reagent/current_reagent = reagent_list[current_list_element]

					R.add_reagent(current_reagent.id, (1 * multiplier) )
					src.remove_reagent(current_reagent.id, 1)

					current_list_element++
					total_transfered++
					src.update_total()
					R.update_total()

				R.handle_reactions()
				handle_reactions()

				return total_transfered

			metabolize(var/mob/M)
				for(var/A in reagent_list)
					var/datum/reagent/R = A
					R.on_mob_life(M)
				update_total()

			handle_reactions()

				if(ismob(my_atom)) return

				for(var/A in typesof(/datum/chemical_reaction) - /datum/chemical_reaction)
					var/datum/chemical_reaction/C = new A()
					var/total_required_reagents = C.required_reagents.len
					var/total_matching_reagents = 0
					var/list/multipliers = new/list()

					for(var/B in C.required_reagents)
						if(has_reagent(B, C.required_reagents[B]))
							total_matching_reagents++
							multipliers += round(get_reagent_amount(B) / C.required_reagents[B])

					if(total_matching_reagents == total_required_reagents)
						var/multiplier = min(multipliers)
						for(var/B in C.required_reagents)
							del_reagent(B)

						if(C.result)
							multiplier = max(multiplier, 1)
							add_reagent(C.result, C.result_amount*multiplier)

						for(var/mob/M in viewers(4, get_turf(my_atom)) )
							M << "[SBLU]\icon[my_atom] The solution begins to bubble.[_S]"

				update_total()
				return 0

			isolate_reagent(var/reagent)
				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id != reagent)
						del_reagent(R.id)
						update_total()

			del_reagent(var/reagent)
				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id == reagent)
						reagent_list -= A
						del(A)
						update_total()
						my_atom.on_reagent_change()
						return 0


				return 1

			update_total()
				total_volume = 0
				for(var/datum/reagent/R in reagent_list)
					if(R.volume < 1)
						del_reagent(R.id)
					else
						total_volume += R.volume

				return 0

			clear_reagents()
				for(var/datum/reagent/R in reagent_list)
					del_reagent(R.id)
				return 0

			reaction(var/atom/A, var/method=TOUCH, var/volume_modifier=0)
				switch(method)
					if(TOUCH)
						for(var/datum/reagent/R in reagent_list)
							if(ismob(A) && R)	R.reaction_mob(A, TOUCH, R.volume+volume_modifier)
							if(isturf(A) && R)	R.reaction_turf(A, R.volume+volume_modifier)
							if(isobj(A) && R)	R.reaction_obj(A, R.volume+volume_modifier)
					if(INGEST)
						for(var/datum/reagent/R in reagent_list)
							if(ismob(A) && R)	if(R)	R.reaction_mob(A, INGEST, R.volume+volume_modifier)
							if(isturf(A) && R)	if(R)	R.reaction_turf(A, R.volume+volume_modifier)
							if(isobj(A) && R)	if(R)	R.reaction_obj(A, R.volume+volume_modifier)
				return

			add_reagent(var/reagent, var/amount)
				if(!isnum(amount)) return 1
				update_total()
				if(total_volume + amount > maximum_volume) amount = (maximum_volume - total_volume)

				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id == reagent)
						R.volume += amount
						update_total()
						my_atom.on_reagent_change()
						return 0

				for(var/A in typesof(/datum/reagent) - /datum/reagent)
					var/datum/reagent/R = new A()
					if (R.id == reagent)
						reagent_list += R
						R.holder = src
						R.volume = amount
						update_total()
						my_atom.on_reagent_change()
						return 0

				return 1

			remove_reagent(var/reagent, var/amount)

				if(!isnum(amount)) return 1

				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id == reagent)
						R.volume -= amount
						update_total()
						handle_reactions()
						my_atom.on_reagent_change()
						return 0

				return 1

			has_reagent(var/reagent, var/amount = -1)

				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id == reagent)
						if(!amount) return 1
						else
							if(R.volume >= amount) return 1
							else return 0

				return 0

			get_reagent_amount(var/reagent)
				for(var/A in reagent_list)
					var/datum/reagent/R = A
					if (R.id == reagent)
						return R.volume

				return 0


atom/proc/create_reagents(var/max_vol)
	reagents = new/datum/reagents(max_vol)
	reagents.my_atom = src

/proc/GetColors(hex)
	hex = uppertext(hex)
	var/hi1 = text2ascii(hex, 2)
	var/lo1 = text2ascii(hex, 3)
	var/hi2 = text2ascii(hex, 4)
	var/lo2 = text2ascii(hex, 5)
	var/hi3 = text2ascii(hex, 6)
	var/lo3 = text2ascii(hex, 7)
	return list(((hi1>= 65 ? hi1-55 : hi1-48)<<4) | (lo1 >= 65 ? lo1-55 : lo1-48),
		((hi2 >= 65 ? hi2-55 : hi2-48)<<4) | (lo2 >= 65 ? lo2-55 : lo2-48),
		((hi3 >= 65 ? hi3-55 : hi3-48)<<4) | (lo3 >= 65 ? lo3-55 : lo3-48))

/proc/mix_color_from_reagents(var/list/reagent_list)
	if(!reagent_list || !reagent_list.len) return 0

	var/list/rgbcolor = list(0,0,0)
	var/finalcolor = 0
	for(var/datum/reagent/re in reagent_list)
		if(!finalcolor)
			rgbcolor = GetColors(re.color)
			finalcolor = re.color
		else
			var/newcolor[3]
			var/prergbcolor[3]
			prergbcolor = rgbcolor
			newcolor = GetColors(re.color)

			rgbcolor[1] = (prergbcolor[1]+newcolor[1])/2
			rgbcolor[2] = (prergbcolor[2]+newcolor[2])/2
			rgbcolor[3] = (prergbcolor[3]+newcolor[3])/2

			finalcolor = rgb(rgbcolor[1], rgbcolor[2], rgbcolor[3])

	return finalcolor
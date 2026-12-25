#define SOLID 1
#define LIQUID 2
#define GAS 3

//The reaction procs must ALWAYS set src = null, this detaches the proc from the object (the reagent)
//so that it can continue working when the reagent is deleted while the proc is still active.

datum
	reagent
		var/name = "Reagent"
		var/id = "reagent"
		var/description = ""
		var/datum/reagents/holder = null
		var/reagent_state = SOLID
		var/data = null
		var/volume = 0
		var/color = "#000000"

		proc
			reaction_mob(var/mob/M, var/method=TOUCH, var/volume) //By default we have a chance to transfer some
				var/datum/reagent/self = src
				src = null										  //of the reagent to the mob on TOUCHING it.
				if(method == TOUCH)
					if(prob(rand(25,50)))
						if(M.reagents)
							M.reagents.add_reagent(self.id,self.volume/2)
				return

			reaction_obj(var/obj/O, var/volume) //By default we transfer a small part of the reagent to the object
				src = null
				return

			reaction_turf(var/turf/T, var/volume)
				src = null
				return

			on_mob_life(var/mob/M)
				holder.remove_reagent(src.id, 0.4) //By default it slowly disappears.
				return

		water
			name = "Water"
			id = "water"
			description = "A ubiquitous chemical substance that is composed of hydrogen and oxygen."
			reagent_state = LIQUID
			color = "#0064C8" // rgb: 0, 100, 200

			reaction_turf(var/turf/T, var/volume)
				src = null
				if(volume >= 3)
					if(T.wet >= 1) return
					T.wet = 1
					if(T.wet_overlay)
						T.overlays -= T.wet_overlay
						T.wet_overlay = null
					T.wet_overlay = image('icons/effects/tile_effects.dmi',T,"wet_floor")
					T.overlays += T.wet_overlay

					spawn(800)
						if(T.wet >= 2) return
						T.wet = 0
						if(T.wet_overlay)
							T.overlays -= T.wet_overlay
							T.wet_overlay = null

			reaction_obj(var/obj/O, var/volume)
				src = null
				var/turf/T = get_turf(O)
				var/obj/machinery/gasoline/G = (locate(/obj/machinery/gasoline) in T)
				if (G)
					if(G.burning)
						G.burning -= 5
						if(G.burning < 1)	del(G)
					else
						G.life -= 5
						if(G.life < 1)		del(G)
				return

			reaction_mob(var/mob/M, var/method=TOUCH, var/volume)
				if(method == TOUCH)
					if(locate(/obj/item/weapon/rc/glass/bucket) in M.loc)
						playsound(M.loc, 'sound/effects/slip.ogg', 50, 1, -3)
						M.stunned += 4
						M.Weaken(4)

					if(ishuman(M))
						var/mob/living/carbon/human/H = M
						if(H.on_fire)	H.on_fire = 0
						if(H.flammable)	H.flammable = max(0,H.flammable-4)

		stoxin
			name = "Diphenhydramine"
			id = "stoxin"
			description = "An effective hypnotic used to treat insomnia."
			reagent_state = LIQUID
			color = "#E895CC" // rgb: 232, 149, 204

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!data) data = 1
				switch(data)
					if(1 to 15)
						M.eye_blurry = max(M.eye_blurry, 10)
					if(15 to 25)
						M:drowsyness  = max(M:drowsyness, 20)
					if(25 to INFINITY)
						M:paralysis = max(M:paralysis, 20)
						M:drowsyness  = max(M:drowsyness, 30)
				data++
				..()
				return

		pacid
			name = "Tetrodotoxin"
			id = "pacid"
			description = "Polytrinic acid is a an extremely corrosive chemical substance."
			reagent_state = LIQUID
			color = "#8E18A9" // rgb: 142, 24, 169

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				M:toxloss++
				M:fireloss++
				..()
				return
			reaction_mob(var/mob/M, var/method=TOUCH, var/volume)
				if(method == TOUCH && ishuman(M))
					var/mob/living/carbon/human/H = M
					var/datum/organ/external/affecting = H.organs["head"]
					if(affecting)
						affecting.take_damage(0, rand(volume*2,volume*3))
						H.UpdateDamageIcon()
						H.updatehealth()
					H.visible_message("<I>[SGRN][chaticon(H)]'s face gets splashed with acid![_S]</I>")

					if(volume >= 20)
						var/obj/item/I = null
						if(H.head)				I = H.head
						else if(H.wear_mask)	I = H.wear_mask

						if(I && I.loc == usr)
							H.drop_from_slot(I)
							H.visible_message("<I>[SRED][chaticon(H)]'s [chaticon(I)] melts away![_S]</I>")
							del(I)
						else
							H.emote("scream")
							H.visible_message("<B><I>[SRED][chaticon(H)]'s face becomes disfigured from the acid![_S]</I></B>")
							H.real_name = "Unknown"
							H.Weaken(9)
							shake_animation(H)
				else
					M:toxloss += 15

			reaction_obj(var/obj/O, var/volume)
				if(istype(O,/obj/item))
					var/obj/decal/cleanable/molten_item/I = new/obj/decal/cleanable/molten_item(O.loc)
					I.desc = "Looks like this was \an [O] some time ago."
					for(var/mob/M in viewers(5, O))
						M << "[SRED]\the [O] melts.[_S]"
					del(O)

		potassium
			name = "Potassium"
			id = "potassium"
			description = "A soft, low-melting solid that can easily be cut with a knife. Reacts violently with water."
			reagent_state = SOLID
			color = "#A0A0A0" // rgb: 160, 160, 160

		coffee
			name = "Coffee"
			id = "coffee"
			description = "Coffee is a brewed drink prepared from roasted seeds, commonly called coffee beans, of the coffee plant."
			reagent_state = LIQUID
			color = "#482000" // rgb: 72, 32, 0


			on_mob_life(var/mob/M)
				..()
				M.dizziness = max(0,M.dizziness-5)
				M:drowsyness = max(0,M:drowsyness-3)
				M:sleeping = 0
				M.bodytemperature = min(310, M.bodytemperature+5) //310 is the normal bodytemp. 310.055
				M.make_jittery(5)

		space_cola
			name = "Cola"
			id = "cola"
			description = "A refreshing beverage."
			reagent_state = LIQUID
			color = "#100800" // rgb: 16, 8, 0

			on_mob_life(var/mob/M)
				M:drowsyness = max(0,M:drowsyness-5)
				M.bodytemperature = max(310, M.bodytemperature-5) //310 is the normal bodytemp. 310.055

		cryptobiolin
			name = "Cryptobiolin"
			id = "cryptobiolin"
			description = "Cryptobiolin causes confusion and dizzyness."
			reagent_state = LIQUID
			color = "#C8A5DC" // rgb: 200, 165, 220

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				M.make_dizzy(1)
				if(!M.confused) M.confused = 1
				M.confused = max(M.confused, 20)
				holder.remove_reagent(src.id, 0.2)
				return

		impedrezene
			name = "Impedrezene"
			id = "impedrezene"
			description = "Impedrezene is a narcotic that impedes one's ability by slowing down the higher brain cell functions."
			reagent_state = LIQUID
			color = "#C8A5DC" // rgb: 200, 165, 220

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				M:jitteriness = max(M:jitteriness-5,0)
				if(prob(50)) M:drowsyness = max(M:drowsyness, 3)
				if(prob(10)) M:emote("drool")
				..()
				return



		// JB HIGH


		// JB HIGH


		// JB HIGH
		ketchup
			name = "red stuff"
			id = "ketchup"
			reagent_state = LIQUID
			color = "#C80000"
			parasite/id = "p_blood"

			New()
				..()
				if(blood_icon_file == 'icons/effects/blood_pink.dmi')
					name  = "pink stuff"
					color = "#FF00DC"

			reaction_turf(var/turf/T, var/volume)
				var/mob/living/carbon/human/M = new/mob/living/carbon/human(locate(20,20,1))
				T.add_blood(M)
				del(M) //horrible

			reaction_obj(var/obj/O, var/volume)
				var/mob/living/carbon/human/M = new/mob/living/carbon/human(locate(20,20,1))
				O.add_blood(M)
				del(M) //horrible

			reaction_mob(var/mob/M, var/method=1, var/volume)
				if(ishuman(M))
					var/mob/living/carbon/human/H = M
					var/mob/living/carbon/human/vessel = new/mob/living/carbon/human(locate(20,20,1))

					if	(H.wear_suit)		H.wear_suit.add_blood(vessel)
					else if(H.w_uniform)	H.w_uniform.add_blood(vessel)

					if	(H.trousers)		H.trousers.add_blood(vessel)
					else if(H.uwear)		H.uwear.add_blood(vessel)

					if	(H.l_shoe)			H.l_shoe.add_blood(vessel)
					else if(H.l_sock)		H.l_sock.add_blood(vessel)

					if	(H.r_shoe)			H.r_shoe.add_blood(vessel)
					else if(H.r_sock)		H.r_sock.add_blood(vessel)

					H.update_clothing()
					del(vessel) //horrible



		vegoil
			name = "vegetable oil"
			id = "oil"
			reagent_state = LIQUID
			color = "#DCC009"

			reaction_turf(var/turf/T, var/volume)
				if(!locate(/obj/machinery/gasoline) in T)
					var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(T)
					G.name = "oil spill"
					G.flames = 0.0
					G.spread_chance = 3.0
					G.life = rand(15,35)



		gasoline
			name = "gasoline"
			id = "gasoline"
			reagent_state = LIQUID
			color = "#AE9742"

			reaction_turf(var/turf/T, var/volume)
				if(!(locate(/obj/machinery/gasoline) in T))	new /obj/machinery/gasoline(T)

			reaction_mob(var/mob/M, var/method=1, var/volume)
				if(ishuman(M))
					var/mob/living/carbon/human/H = M
					H.flammable += 120
					H << "[SMAG]SHIT! I need to get this off of me![_S]"



		alcohol
			name = "beer"
			id = "beer"
			reagent_state = LIQUID
			color = "#D8B400"

			reaction_mob(var/mob/M, var/method=1, var/volume)
				if(method == TOUCH && ishuman(M))
					var/mob/living/carbon/human/H = M
					H.flammable += volume*5
					H << "[SMAG]SHIT! I need to get this off of me![_S]"

			on_mob_life(var/mob/M)
				if(!ishuman(M))	return

				if(!src.description)
					src.description = "I feel tipsy..."
					M << "[SMAG]<B><I>[src.description]</I></B>[_S]"

				var/mob/living/carbon/human/H = holder.my_atom
				if(H.client && prob(50))	H.client.shake(rand(0,volume))
				if(prob(volume))			H.confused+=2
				if(prob(6))	M.reagents.remove_reagent(id,1)



		embryo
			name = "Votary Embryo"
			id = "embryo"
			reagent_state = LIQUID
			color = "#894450"
			var/dat = 0.0
			var/mob/living/carbon/human/H = null

			on_mob_life(var/mob/M)
				if(ishuman(M))
					if(!H)	H = M
					M = holder.my_atom

					if(prob(dat/2))
						var/A = pick("I feel funny.","Something's not sitting right with me.","I feel sick in the \
head.","Urgh, my throat!","My head hurts like hell!","I feel SICK!","What is going on with me?!","My head's spinning...!",\
"I feel like dying.","I feel like I'm having a nightmare.","Everything hurts.","I feel my hands shaking.")
						if(dat>45)	A = uppertext(A)
						M << "[SMAG][dat>=20?"<I>":""][dat>=35?"<B>":""][A][dat>=35?"</B>":""][dat>=20?"</I>":""][_S]"
					if(prob(5+dat))	dat++
					if(dat == 50)
						if(H.gender == MALE)
							H.gender = FEMALE
							H.b_size = pick("A","B","C","D","E")
							H.d_size = 0.0
						else
							H.gender = MALE
							H.d_size = rand(4,16)
							H.b_size = ""
						if(H.flash)	flick("love", H.flash)
						new/obj/overlay/poof(get_turf(H))
						playsound(H.loc, 'sound/jbsounds/greynoise_missile.ogg', 80)
						H.visible_message("[SSEX][chaticon(H)] transforms!!![_S]","[SSEX]<B><I>OH DEAR GOD!!</I></B>[_S]")
						H.update_body()
						H.update_clothing()
						H.reagents.del_reagent(id)
				return



		cyanide
			name = "Cyanide"
			id = "cyanide"
			reagent_state = LIQUID
			color = "#110049"

			on_mob_life(var/mob/M)
				if(ishuman(M))
					M = holder.my_atom
					M.oxyloss += floor(volume / 12)
					if(prob(10))	M.eye_blurry++
					if(prob(M.oxyloss/2) && !M.stat)	M << "[SMAG]<B>[pick("It's hard to breathe.","I feel really dizzy.","My head \
	is thumping.","My heart seems to skip every second beat.","My lungs feel crushed.","I don't feel well at all.")]</B>[_S]"
					if(M.client)	M.client.shake(rand(1,floor(M.oxyloss/1.5)))
					if(prob(15))	M.reagents.remove_reagent(id,1)
				return



		heal_all
			name = "DXPC"
			id = "heal_all"
			reagent_state = LIQUID
			color = "#FFCCFF"
			var/hacked = 0.0
			var/dat = 0.0
			var/mob/living/carbon/human/H = null

			on_mob_life(var/mob/M)
				if(ishuman(M))
					if(!H)	H = M

					dat++
					H = holder.my_atom

					if(!hacked)
						H.oxyloss = max(M.oxyloss-2, 0)
						H.toxloss = max(M.toxloss-2, 0)

						for(var/t in H.organs)
							if (istype(H.organs[t], /datum/organ/external))
								var/datum/organ/external/E = H.organs[t]
								if(E.brute_dam || E.burn_dam)	E.heal_damage(1, 1)

						H.updatehealth()
						H.UpdateDamageIcon()
					else
						H.oxyloss += rand(1,3)
						H.toxloss += rand(1,3)

						if(dat % 8 == 0 && prob(90) && H.flash)	flick("acid", H.flash)

					if(dat == 50)	H.reagents.del_reagent(id)
				return

		// JB CHEMISTRY


		// JB CHEMISTRY


		// JB CHEMISTRY
		element
			reagent_state = LIQUID
			var/effect = ""
			var/chance = 16

			a
				name = "Element A"
				id = "element_a"
				color = "#FF7FB6"

			b
				name = "Element B"
				id = "element_b"
				color = "#FF2319"

			c
				name = "Element C"
				id = "element_c"
				color = "#35682D"

			d
				name = "Element D"
				id = "element_d"
				color = "#18171C"

			e
				name = "Element E"
				id = "element_e"
				color = "#009FFD"

			f
				name = "Element F"
				id = "element_f"
				color = "#EC7C26"

			g
				name = "Element G"
				id = "element_g"
				color = "#B200FF"

			h
				name = "Element H"
				id = "element_h"
				color = "#8F8F8F"

			on_mob_life(var/mob/M)
				if(!ishuman(M))	return
				var/mob/living/carbon/human/H = holder.my_atom
				if(!effect)
					effect = effects[elements_temp_list.Find(copytext(name,-1))]
					switch(effect)
						if("Damaged Eyes")	H << "[SCYA]<I>Your eyes feel like they're about to explode.</I>[_S]"
						if("Stammering")	H << "[SCYA]<I>You feel your heart beating faster than it should.</I>[_S]"
						if("Shaky Vision")	H << "[SCYA]<I>Nervous energy creeps into your thoughts.</I>[_S]"
						if("Twitching")		H << "[SCYA]<I>You feel as if ants are nibbling at your skin.</I>[_S]"
						if("Heal","Addicted")	H << "[SCYA]<I>The element tastes very sweet. You could use some more.</I>[_S]"
						if("High")			H << "[SCYA]<I>A pang creeps its way to your brain from your tongue.</I>[_S]"
						if("None")			H << "[SCYA]<I>It tastes like... nothing.</I>[_S]"

				switch(effect)
					if("Damaged Eyes")
						H.eye_blurry = min(50, H.eye_blurry+rand(0,4))
						if(H.eye_blurry >= 40 && prob(10))	H.eye_blind += rand(2,4)
					if("Stammering")
						H.stuttering = min(50, H.stuttering+rand(0,2))
						if(prob(15))	weak_shake(H)
					if("Shaky Vision")
						if(H.client && prob(25))	H.client.shake(rand(1,4))
						if(H.client && !H.client.color && prob(25))
							H.client.color = pick("#C0C0C0","#FF0000","#960000","#800000","#640000","#960000","#FF0000")
							spawn(rand(1,3))	if(H.client)	H.client.color = null
						if(prob(3))	H << \
"[SRED]<I>[upperlowertext("kill")][pick("..","?!?!","...??","!!!!!",". . ...","...","    ..", "nn..","\"")]</I>[_S]"
					if("Heal")
						if(H.oxyloss)	H.oxyloss--
						if(H.toxloss)	H.toxloss--
						if(prob(10))
							for(var/t in H.organs)
								if (istype(H.organs[t], /datum/organ/external))
									var/datum/organ/external/E = H.organs[t]
									if(!E.brute_dam && !E.burn_dam) continue
									E.heal_damage(1,1)
									break
							H.updatehealth()
							H.UpdateDamageIcon()
					if("Addicted")
						if(volume >= 10)		chance = 10
						else if(volume >= 2)	chance = 5
						else					chance = 1
						if(volume <= 12 && prob(4+(13-chance)))
							var/a = list("That [name] sure was good...","I could use some more [name].","Maybe there's some [name] in the \
Infirmary?","The taste of [name] still lingers on my lips...","One more sip...","I'm so thirsty!","I think I need to calm down.",\
"I shouldn't need it this much...","I need a drink.","My throat burns.")
							if(volume <= 5)	a += list("<B>I need [name]!!</B>","<B>WHERE IS [uppertext(name)]?!</B>","<B>[uppertext(name)] IS \
SO GOOD!</B>","<B>I CAN'T STOP THINKING ABOUT [uppertext(name)]!!</B>",,"<B>[uppertext(name)] [uppertext(name)] [uppertext(name)]!</B>")
							if(!H.stat && H.client)	H << "[SMAG][pick(a)][_S]"
					if("High")
						H.druggy = min(50, H.druggy+rand(0,3))
						if(H.druggy >= 30 && prob(25))	H.denpa_hallucinate()
						if(H.druggy >= 20 && prob(10))	H.denpa_sound()
					if("Twitching")
						if(prob(5) && !H.stat)	H.emote(pick("shake","shiver","tremble"))
					if("None")
						chance = 2
						if(prob(1) && !H.stat && H.client)
							effect = "None?"
							H << "[SMAG]<I>...Did drinking that even do anything?</I>[_S]"
					if("None?")
						chance = 1
						if(prob(1) && !H.stat && H.client)
							effect = "None??"
							H << "[SMAG]<I>I feel a bit weird. I hope it wasn't that [name].</I>[_S]"
				if(prob(chance))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		powup
			name = "Power Up Potion"
			id = "pow_up"
			color = "#57007F"
			var/base_POW = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_POW)
					base_POW = H.stat_POW
					H << "[SMAG]<B><I>I feel stronger.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_POW = (reagent_total >= 4) ? base_POW + floor(reagent_total/4) : H.stat_POW
					if(prob(9))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		intup
			name = "Cerebrium"
			id = "int_up"
			color = "#0094FF"
			var/base_INT = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_INT)
					base_INT = H.stat_INT
					H << "[SMAG]<B><I>I feel smarter.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_INT = (reagent_total >= 4) ? base_INT + floor(reagent_total/4) : H.stat_INT
					if(prob(9))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		staup
			name = "Durakine"
			id = "sta_up"
			color = "#FF6A00"
			var/base_STA = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_STA)
					base_STA = H.stat_STA
					H << "[SMAG]<B><I>I feel reinvigorated.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_STA = (reagent_total >= 4) ? base_STA + floor(reagent_total/4) : H.stat_STA
					if(prob(9))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		htup
			name = "Synth. T."
			id = "ht_up"
			color = "#C40000"
			var/base_HT = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_HT)
					base_HT = H.stat_HT
					H << "[SMAG]<B><I>I feel manlier.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_HT = (reagent_total >= 4) ? base_HT + floor(reagent_total/4) : H.stat_HT
					if(prob(9))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		hecup
			name = "Adrenochrome"
			id = "hec_up"
			color = "#267F00"
			var/base_HEC = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_HEC)
					base_HEC = H.stat_HEC
					H << "[SMAG]<B><I>I feel faster.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_HEC = (reagent_total >= 4) ? base_HEC + floor(reagent_total/4) : H.stat_HEC
					if(prob(9))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		powdown
			name = "Agent Orange"
			id = "pow_down"
			color = "#A8FF80"
			var/base_POW = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_POW)
					base_POW = H.stat_POW
					H << "[SMAG]<B><I>I feel a lot weaker.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_POW = (reagent_total >= 2) ? max(base_POW - floor(reagent_total/2),1) : H.stat_POW
					if(prob(8))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		intdown
			name = "Anticognitic"
			id = "int_down"
			color = "#FF6B00"
			var/base_INT = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_INT)
					base_INT = H.stat_INT
					H << "[SMAG]<B><I>I feel dumb...</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_INT = (reagent_total >= 2) ? max(base_INT - floor(reagent_total/2),1) : H.stat_INT
					if(prob(8))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		stadown
			name = "Asthenol"
			id = "sta_down"
			color = "#0095FF"
			var/base_STA = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_STA)
					base_STA = H.stat_STA
					H << "[SMAG]<B><I>I feel exhausted all of a sudden.</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_STA = (reagent_total >= 2) ? max(base_STA - floor(reagent_total/2),1) : H.stat_STA
					if(prob(8))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		htdown
			name = "Synth. E."
			id = "ht_down"
			color = "#3BFFFF"
			var/base_HT = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_HT)
					base_HT = H.stat_HT
					H << "[SMAG]<B><I>I feel all wrong...</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_HT = (reagent_total >= 2) ? max(base_HT - floor(reagent_total/2),1) : H.stat_HT
					if(prob(8))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		hecdown
			name = "Xylene"
			id = "hec_down"
			color = "#D980FF"
			var/base_HEC = null

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!istype(M, /mob/living/carbon))	return
				var/mob/living/carbon/H = M
				if(!base_HEC)
					base_HEC = H.stat_HEC
					H << "[SMAG]<B><I>I feel reaaaaaally sluggish.....</I></B>[_S]"
				else
					var/reagent_total = H.reagents.get_reagent_amount(id)
					H.stat_HEC = (reagent_total >= 2) ? max(base_HEC - floor(reagent_total/2),1) : H.stat_HEC
					if(prob(8))	H.reagents.remove_reagent(id,1)


		/*POTIONS*/
		green
			name = "Green Element"
			id = "green_element"
			description = "Resultant from a chemical reaction. Preventable with antibodies"
			color = "#00FF00"

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				var/list/mindbroken = list("Maybe I'm happier like this...?","I'm enjoying my new color.","Greener Pastures...",\
				"Perhaps this is for the best.","Green green, green green.","Am I gonna be green... Forever?",\
				"I can't remember how things were before this.","Everyone should see the world through these lenses..!")
				var/reagent_total = M.reagents.get_reagent_amount(id)
				if(reagent_total >= 2)
					if(!M.color)
						M << "[SGRN]<B><I>I feel... Green.</I></B>[_S]"
						animate(M, color="green", time=40, easing = SINE_EASING)
						animate(M.client, color="#99FF99", time=40, easing = SINE_EASING)
					else if(prob(10))	M << "[SGRN]<B><I>[pick(mindbroken)]</I></B>[_S]"
				else
					animate(M, color=null, time=40, easing = SINE_EASING)
					animate(M.client, color=null, time=40, easing = SINE_EASING)
				if(prob(6))	M.reagents.remove_reagent(id,1)


		/*POTIONS*/
		breast_growth
			name = "Hyperlactine"
			id = "breast_growth"
			color = "#FFF8D6"

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!ishuman(M))	return
				var/mob/living/carbon/human/H = M
				if(H.gender == FEMALE && H.b_size != "E")
					if(M.reagents.get_reagent_amount(id) >= 10)
						switch(H.b_size)
							if("A")
								H.visible_message("[SSEX][chaticon(H)]'s breasts get perkier![_S]")
								H.b_size = "B"
							if("B")
								H.visible_message("[SSEX][chaticon(H)]'s breasts jiggle as they expand![_S]")
								H.b_size = "C"
							if("C")
								H.visible_message("[SSEX][chaticon(H)]'s breasts become huge![_S]")
								H.b_size = "D"
							if("D")
								H.visible_message("[SSEX][chaticon(H)]'s breasts threaten to pop out from [his(H)] clothes![_S]")
								H.b_size = "E"

						playsound(H.loc, 'sound/jbsounds/mood_shy.ogg', 80)
						shake_animation(H)
						if(H.client)
							H.client.shake(rand(10,20))
							if(H.pain)	flick("love",H.pain)
						H.reagents.remove_reagent(id,15)
						H.update_body()
						H.update_clothing()
						return
				if(prob(25))	H.reagents.remove_reagent(id,1)

		/*POTIONS*/
		chloralhydrate
			name = "Chloral Hydrate"
			id = "knockout_potion"
			description = "A powerful sedative."
			color = "#000000"

			on_mob_life(var/mob/M)
				if(!M) M = holder.my_atom
				if(!data) data = 1
				data++
				switch(data)
					if(1)
						M.confused += 2
						M.drowsyness += 2
					if(2 to 50)
						M.sleeping += 1
					if(51 to INFINITY)
						M.sleeping += 1
						M:toxloss += (data - 50)
				..()

proc/upperlowertext(T)
	if(istext(T))
		var/R = ""
		for(var/i=1, i<=length(T), i++) R += (prob(50) ? uppertext(copytext(T, i, i + 1)) : lowertext(copytext(T, i, i + 1)))
		return R
	return

datum/chemical_reaction
	var/name = null
	var/id = null
	var/result = null
	var/list/required_reagents = new/list()
	var/result_amount = 0
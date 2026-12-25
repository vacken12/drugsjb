/obj/item/weapon/rc
	name = "Container"
	desc = "..."
	icon = 'icons/obj/chemical.dmi'
	icon_state = null
	w_class = 1
	var/amount_per_transfer_from_this = 5
	var/reagent_size_initial = 50
	var/list/chemicals_to_add = list()

	New()
		var/datum/reagents/R = new/datum/reagents(reagent_size_initial)
		reagents = R
		R.my_atom = src
		if(chemicals_to_add.len)	for(var/A in chemicals_to_add)	R.add_reagent(A, chemicals_to_add[A])

	attackby(obj/item/weapon/W as obj, mob/user as mob)
		return
	attack_self(mob/user as mob)
		return
	attack(mob/M as mob, mob/user as mob, def_zone, params)
		return
	attackby(obj/item/I as obj, mob/user as mob)
		return
	afterattack(obj/target, mob/user , flag)
		return


/// (Mixing)Glass.

/obj/item/weapon/rc/glass/
	name = " "
	desc = " "
	icon = 'icons/obj/chemical.dmi'
	icon_state = "null"
	item_state = "null"
	amount_per_transfer_from_this = 10
	flags = FPRINT | TABLEPASS | OPENCONTAINER
	dropsound = list('sound/jbsounds/drop_glass.ogg')
	throwforce = 0.0

	examine()
		set src in view(2)
		..()
		usr << "[SBLU]It contains:[_S]"
		if(!reagents) return
		if(reagents.reagent_list.len)
			for(var/datum/reagent/R in reagents.reagent_list)
				usr << "[SBLU][R.volume] units of [R.name][_S]"
		else
			usr << "[SBLU]Nothing.[_S]"

	afterattack(obj/target, mob/user , flag)
		if(ismob(target) && target.reagents && reagents.total_volume)
			if(user.a_intent == "help")
				if(user != target)
					user.visible_message("[SRED][chaticon(user)] is trying to feed [chaticon(target)] [chaticon(src)].[_S]")
					if(!do_after(user, 50))	return
					user.visible_message("[SBLU][chaticon(user)] feeds [chaticon(target)] the contents of [chaticon(src)].[_S]",\
					"[SBLU]You feed [chaticon(target)] the contents of [chaticon(src)].[_S]")
				else
					user.visible_message("[SBLU][chaticon(user)] drinks from [chaticon(src)].[_S]")
				src.reagents.trans_to(target, 10)
				playsound(target.loc, 'sound/jbsounds/food_drink.ogg', rand(10,50), 1)
			else
				user.visible_message("[SRED][chaticon(target)] has been splashed with something by [chaticon(user)]![_S]",\
				"[SBLU]You splash the solution onto [chaticon(target)].[_S]")
				src.reagents.reaction(target, TOUCH)
				playsound(user.loc, 'sound/jbsounds/bucketsplash.ogg', 75)
				spawn(5) src.reagents.clear_reagents()
			return
		else if(target.is_open_container() && target.reagents) //Something like a glass. Player probably wants to transfer TO it.
			if(!reagents.total_volume)
				user << "[SRED][chaticon(src)] is empty.[_S]"
				return

			if(target.reagents.total_volume >= target.reagents.maximum_volume)
				user << "[SRED][chaticon(target)] is full.[_S]"
				return

			var/trans = src.reagents.trans_to(target, 10)
			user << "[SBLU]You transfer [trans] units of the solution to [chaticon(target)].[_S]"

		else if(reagents.total_volume && \
		!istype(target,/obj/mix_flask)&& !istype(target, /obj/container) && !istype(target, /obj/sink) && !istype(target,/obj/table) && \
		!istype(target,/obj/closet) && !istype(target,/obj/item/weapon/storage) && !istype(target, /obj/machinery/stove) && \
		!istype(target,/obj/machinery/door) && !istype(target, /obj/item/weapon/extinguisher))
			playsound(user.loc, 'sound/jbsounds/bucketsplash.ogg', 75)
			user.visible_message("[SBLU][chaticon(user)] splashes the solution onto [chaticon(target)]![_S]",\
			"[SBLU]You splash the solution onto [chaticon(target)].[_S]")
			src.reagents.reaction(target, TOUCH, src.reagents.total_volume)
			spawn(5) src.reagents.clear_reagents()
			return

	on_reagent_change()
		overlays.Cut()

		if(reagents.total_volume)
			var/image/filling = image('icons/obj/chemical2.dmi', src, "[icon_state]10")

			var/percent = round((reagents.total_volume / reagents.maximum_volume) * 100)
			switch(percent)
				if(0 to 9)		filling.icon_state = "[icon_state]-10"
				if(10 to 24) 	filling.icon_state = "[icon_state]10"
				if(25 to 49)	filling.icon_state = "[icon_state]25"
				if(50 to 74)	filling.icon_state = "[icon_state]50"
				if(75 to 79)	filling.icon_state = "[icon_state]75"
				if(80 to 90)	filling.icon_state = "[icon_state]80"
				if(91 to INFINITY)	filling.icon_state = "[icon_state]100"

			filling.icon += mix_color_from_reagents(reagents.reagent_list)
			overlays += filling

/// (Mixing)Glass. END



/// Droppers.

/obj/item/weapon/rc/dropper
	name = "Dropper"
	desc = "A dropper. Transfers 5 units."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "dropper0"
	amount_per_transfer_from_this = 5
	reagent_size_initial = 5
	var/filled = 0

	afterattack(obj/target, mob/user , flag)
		if(!target.reagents) return

		if(filled)

			if(target.reagents.total_volume >= target.reagents.maximum_volume)
				user << "[SRED][target] is full.[_S]"
				return

			if(!target.is_open_container() && !ismob(target) && !istype(target,/obj/item/weapon/rc/food))
				user << "[SRED]You cannot directly fill this object.[_S]"
				return

			if(ismob(target))
				user.visible_message("[SRED][chaticon(user)] drips something onto [chaticon(target)]![_S]")
				src.reagents.reaction(target, TOUCH)
			else	spawn(5) src.reagents.trans_to(target, 5)
			user << "[SBLU]You transfer 5 units of the solution.[_S]"
			filled = 0
			icon_state = "dropper[filled]"

		else

			if(!target.is_open_container())
				user << "[SRED]You cannot directly remove reagents from [chaticon(target)].[_S]"
				return

			if(!target.reagents.total_volume)
				user << "[SRED][chaticon(target)] is empty.[_S]"
				return

			target.reagents.trans_to(src, 5)

			user << "[SBLU]You fill the dropper with 5 units of the solution.[_S]"

			filled = 1
			icon_state = "dropper[filled]"

		return

/// Droppers. END



/// Syringes.

/obj/item/weapon/rc/syringe
	name = "Syringe"
	desc = "Remember, this isn't a toy."
	icon = 'icons/obj/syringe.dmi'
	item_state = "syringe_0"
	icon_state = "0"
	amount_per_transfer_from_this = 5
	reagent_size_initial = 15
	var/mode = "d"

	on_reagent_change()
		update_icon()

	pickup(mob/user)
		..()
		update_icon()

	dropped(mob/user)
		..()
		update_icon()

	attack_self(mob/user as mob)
		switch(mode)
			if("d")
				mode = "i"
			if("i")
				mode = "d"
		update_icon()

	attack_hand()
		..()
		update_icon()

	attackby(obj/item/I as obj, mob/user as mob)
		return

	afterattack(obj/target, mob/user , flag)
		if(!target.reagents) return

		switch(mode)
			if("d")
				if(!target.reagents.total_volume && !ismob(target))
					user << "[SRED][target] is empty.[_S]"
					return

				if(reagents.total_volume >= reagents.maximum_volume)
					user << "[SRED]The syringe is full.[_S]"
					return

				if(ismob(target))
					if(istype(target, /mob/living/carbon))
						var/mob/living/carbon/T = target
						var/K = "ketchup"
						user.visible_message("[SGRN][chaticon(user)] is trying to take a blood sample from [chaticon(T)].[_S]")
						if(!do_mob(user, T, 50))	return
						if(T.mind && (T.mind.special_role in list("Absorbed", "Parasite", "Parasite Hunter")))	K = "p_blood"
						src.reagents.add_reagent(K, 5)
						user.visible_message("[SRED][chaticon(user)] takes a blood sample from [chaticon(T)].[_S]",\
						"[SBLU]You take a blood sample from [chaticon(T)].[_S]")
						playsound(user.loc, 'sound/jbsounds/syringe_insert.ogg', 60)
					return

				if(!target.is_open_container())
					user << "[SRED]You cannot directly remove reagents from this object.[_S]"
					return

				target.reagents.trans_to(src, 5)

				user << "[SBLU]You fill the syringe with 5 units of the solution.[_S]"

			if("i")
				if(!reagents.total_volume)
					user << "[SRED]The Syringe is empty.[_S]"
					return

				if(target.reagents.total_volume >= target.reagents.maximum_volume)
					user << "[SRED][target] is full.[_S]"
					return

				if(!target.is_open_container() && !ismob(target) && !istype(target,/obj/item/weapon/rc/food))
					user << "[SRED]You cannot directly fill this object.[_S]"
					return

				if(ismob(target) && target != user)
					user.visible_message("[SRED][chaticon(user)] is trying to inject [chaticon(target)]![_S]")
					if(!do_mob(user, target, 30)) return
					user.visible_message("[SRED][chaticon(user)] injects [chaticon(target)] with the syringe![_S]")
					src.reagents.reaction(target, INGEST)
					playsound(user.loc, 'sound/jbsounds/syringe_insert.ogg', 60)
				if(ismob(target) && target == user)
					src.reagents.reaction(target, INGEST)

				src.reagents.trans_to(target, 5)
				user << "[SBLU]You inject 5 units of the solution. The syringe now contains [src.reagents.total_volume] units.[_S]"
		return

	proc
		update_icon()
			var/rounded_vol = round(reagents.total_volume,5)
			if(ismob(loc))
				icon_state = "[mode][rounded_vol]"
			else
				icon_state = "[rounded_vol]"
			item_state = "syringe_[rounded_vol]"


/// Syringes. END


/// Snacks.

/obj/item/weapon/rc/food
	var/heal_amt = 0
	proc
		heal(var/mob/M)
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				for(var/A in H.organs)
					var/datum/organ/external/affecting = null
					if(!H.organs[A])	continue
					affecting = H.organs[A]
					if(!istype(affecting, /datum/organ/external))	continue
					if(affecting.heal_damage(src.heal_amt, src.heal_amt))
						H.UpdateDamageIcon()
					else
						H.UpdateDamage()
			else
				M.bruteloss = max(0, M.bruteloss - src.heal_amt)
				M.fireloss = max(0, M.fireloss - src.heal_amt)
			M.updatehealth()

/obj/item/weapon/rc/food/snacks
	name = "snack"
	desc = "yummy"
	icon = 'icons/obj/food.dmi'
	icon_state = null
	reagent_size_initial = 10
	var/amount = 3
	var/hashiable = 0.0

	attackby(obj/item/weapon/W as obj, mob/user as mob)
		return

	attack_self(mob/user as mob)
		return

	attack(mob/M as mob, mob/user as mob, def_zone, params)
		if(!src.amount)
			if(istype(src,/obj/item/weapon/rc/food/snacks/banana))	return 0
			user << "[SRED]None of [src] left, oh no![_S]"
			del(src)
			return 0
		if(ishuman(M))
			if(M == user)
				var/msg = (def_zone == "hashieat") ? " using <B>the hashi</B>" : ""
				user.visible_message("[SBLU][chaticon(user)] takes a bite of [chaticon(src)][msg].[_S]",\
				"[SBLU]You take a bite of [chaticon(src)][msg].[_S]")
				if(reagents.total_volume)
					reagents.reaction(M, INGEST)
					reagents.trans_to(M, reagents.total_volume)
				src.amount--
				src.heal(M)
				playsound(M.loc, "eat", rand(40,70), 1)
				if(!src.amount)
					if(istype(src,/obj/item/weapon/rc/food/snacks/banana))
						src.name = "banana peel"
						src.desc = "There's something funny about this, but you're not falling for it."
						src.icon_state = "banana_peel"
						src.item_state = "banana"
						return 1
					del(src)
				return 1
			else
				user.visible_message("[SRED][chaticon(user)] attempts to feed [chaticon(M)] [chaticon(src)].[_S]")
				if(!do_mob(user, M, 20)) return
				user.visible_message("[chaticon(user)] feeds [chaticon(M)] [chaticon(src)].")

				if(reagents.total_volume)
					reagents.reaction(M, INGEST)
					reagents.trans_to(M, reagents.total_volume)
				src.amount--
				src.heal(M)
				playsound(M.loc, "eat", rand(40,70), 1)
				if(!src.amount)
					if(istype(src,/obj/item/weapon/rc/food/snacks/banana))
						src.name = "banana peel"
						src.desc = "There's something funny about this, but you're not falling for it."
						src.icon_state = "banana_peel"
						src.item_state = "banana"
						return 1
					del(src)
				return 1


		return 0

	attackby(obj/item/I as obj, mob/user as mob)
		return
	afterattack(obj/target, mob/user , flag)
		return


/// Snacks. END



/// Drinks.

/obj/item/weapon/rc/food/drinks
	name = "drink"
	desc = "yummy"
	icon = 'icons/obj/food.dmi'
	dropsound = list('sound/jbsounds/drop_can.ogg')
	icon_state = null
	flags = FPRINT | TABLEPASS
	var/gulp_size = 5
	throwforce = 7.0

	New()
		..()
		update_gulp_size()

	proc
		update_gulp_size()
			gulp_size = round(reagents.total_volume / 5)
			if (gulp_size < 5) gulp_size = 5

	on_reagent_change()
		update_gulp_size()

	attackby(obj/item/weapon/W as obj, mob/user as mob)
		return
	attack_self(mob/user as mob)
		if(!(src.flags & OPENCONTAINER))
			user.visible_message("[chaticon(user)] opens the can of [chaticon(src)].")
			playsound(user.loc,'sound/jbsounds/can_open.ogg', rand(20,60))
			flags = FPRINT | TABLEPASS | OPENCONTAINER
		return
	attack(mob/M as mob, mob/user as mob, def_zone, params)
		var/datum/reagents/R = src.reagents

		if(!(src.flags & OPENCONTAINER))	return

		if(!R.total_volume || !R)
			user << "[SRED]None of [src] left, oh no![_S]"
			return 0

		if(M == user)
			user.visible_message("[SBLU][chaticon(user)] swallows a gulp of [chaticon(src)].[_S]",\
			"[SBLU]You swallow a gulp of [chaticon(src)].[_S]")
			if(reagents.total_volume)
				reagents.reaction(M, INGEST)
				reagents.trans_to(M, gulp_size)

			playsound(M.loc, 'sound/jbsounds/food_drink.ogg', rand(10,50), 1)
			return 1

		else if( ishuman(M) )

			user.visible_message("[SRED][chaticon(user)] attempts to feed [chaticon(M)] [chaticon(src)].[_S]")
			if(!do_mob(user, M, 20)) return
			user.visible_message("[chaticon(user)] feeds [chaticon(M)] [chaticon(src)].")

			if(reagents.total_volume)
				reagents.reaction(M, INGEST)
				reagents.trans_to(M, gulp_size)

			playsound(M.loc, 'sound/jbsounds/food_drink.ogg', rand(10,50), 1)
			return 1

		return 0

	attackby(obj/item/I as obj, mob/user as mob)
		return

	afterattack(obj/target, mob/user , flag)

		if(target.is_open_container())
			if(!reagents.total_volume)
				user << "[SRED][src] is empty.[_S]"
				return

			if(target.reagents.total_volume >= target.reagents.maximum_volume)
				user << "[SRED][target] is full.[_S]"
				return

			var/trans = src.reagents.trans_to(target, 10)
			user << "[SBLU]You transfer [trans] units of the solution to [target].[_S]"

		return

/// Drinks. END



/// Pills.

/obj/item/weapon/rc/pill
	name = "pill"
	desc = "a pill."
	icon = 'icons/obj/chemical.dmi'
	icon_state = null
	item_state = "pill"
	reagent_size_initial = 100

	attackby(obj/item/weapon/W as obj, mob/user as mob)
		return
	attack_self(mob/user as mob)
		return
	attack(mob/M as mob, mob/user as mob, def_zone, params)
		if(M == user)
			M << "[SBLU]You swallow [src].[_S]"
			if(reagents.total_volume)
				reagents.reaction(M, INGEST)
				spawn(5)
					reagents.trans_to(M, reagents.total_volume)
					del(src)
			else
				del(src)
			return 1

		else if(ishuman(M) )

			user.visible_message("[SRED][user] attempts to force [M] to swallow [src].[_S]")

			if(!do_mob(user, M, 50)) return

			user.visible_message("[SRED][user] forces [M] to swallow [src].[_S]")

			if(reagents.total_volume)
				reagents.reaction(M, INGEST)
				spawn(5)
					reagents.trans_to(M, reagents.total_volume)
					del(src)
			else
				del(src)

			return 1

		return 0

	attackby(obj/item/I as obj, mob/user as mob)
		return

	afterattack(obj/target, mob/user , flag)
		if(!target.reagents)	return

		if( istype(target, /obj/item/weapon/rc/glass) || istype(target, /obj/item/weapon/rc/food) )
			if( istype(target, /obj/item/weapon/rc/food/drinks) && !(target.flags & OPENCONTAINER) )
				user << "[SRED][chaticon(target)] isn't open.[_S]"
				return
			reagents.trans_to(target, reagents.total_volume)
			user.visible_message("[SRED][chaticon(user)] puts something in [chaticon(target)].[_S]",\
			"[SBLU]You crush the pill over [chaticon(target)].[_S]")
			del(src)
		return

/obj/item/weapon/rc/pill/stox
	name = "Restamin"
	desc = "Commonly used to treat insomnia."
	icon_state = "pill8"
	chemicals_to_add = list("stoxin"=30)


/// Pills. END



/// Subtypes.


//Glasses
/obj/item/weapon/rc/glass/bucket
	desc = "It's a bucket."
	name = "bucket"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bucket"
	item_state = "bucket"
	dropsound = list('sound/jbsounds/bucketdrop.ogg')
	amount_per_transfer_from_this = 10
	w_class = 4
	reagent_size_initial = 30
	flags = FPRINT | OPENCONTAINER

/obj/item/weapon/rc/glass/bottle/
	name = "bottle"
	desc = "A small bottle."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle16"
	item_state = "beaker"
	amount_per_transfer_from_this = 10
	reagent_size_initial = 30
	flags = FPRINT | TABLEPASS | OPENCONTAINER
	w_class = 1.0

/obj/item/weapon/rc/glass/bottle/toxin
	name = "toxin bottle"
	icon_state = "bottle12"
	amount_per_transfer_from_this = 5
	chemicals_to_add = list("pacid"=30)

/obj/item/weapon/rc/glass/bottle/stoxin
	name = "sleep-toxin bottle"
	icon_state = "bottle20"
	amount_per_transfer_from_this = 5
	chemicals_to_add = list("stoxin"=30)


/obj/item/weapon/rc/glass/beaker
	name = "beaker"
	desc = "A beaker. Can hold up to 30 units."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "beaker"
	item_state = "beaker"
	w_class = 3.0

//Snacks
/obj/item/weapon/rc/food/snacks/humanmeat
	name = "meat"
	icon_state = "meat"
	item_state = "meat"
	desc = "Who did this come from..? Just some food for thought."
	amount = 1
	var/subjectname = ""
	var/subjectjob = null
	dropsound = list('sound/jbsounds/drop_flesh.ogg')
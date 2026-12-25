/*HASHI*/
/obj/item/weapon/hashi
	name = "hashi"
	icon = 'icons/obj/food.dmi'
	icon_state = "hashi"
	desc = "When eating, etiquette is to never stab your food using these! Doing so to other students is situational."
	attack_type = "NONE"
	color = "#C0A87C"
	w_class = 3.0
	force = 3.0
	dropsound = list('sound/jbsounds/table_set.ogg')
	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')

	New()
		..()
		if(prob(15))	color = pick("#D46972","#6F90CE")

	afterattack(obj/target, mob/user , flag)
		if(istype(target,/obj/item/weapon/rc/food/snacks))
			var/obj/item/weapon/rc/food/snacks/S = target
			if(!S.hashiable)	return
			S.attack(user, user, "hashieat")

/*KETCHUP*/
/obj/item/weapon/rc/ketchup
	name = "ketchup bottle"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "ketchup"
	desc = "Only victim here was a fruit."
	reagent_size_initial = 30
	chemicals_to_add = list("ketchup"=25)

/obj/item/weapon/rc/ketchup/attack(mob/M as mob, mob/user as mob, def_zone, params)
	return

/obj/item/weapon/rc/ketchup/afterattack(obj/target, mob/user , flag)
	if(istype(target,/obj/machinery/stove))
		var/obj/machinery/stove/S = target
		if(S.holding_pot)	target = S.holding_pot
	if(reagents.reagent_list.len && src.reagents.total_volume)
		if(!ismob(src.loc))	return
		if(!target.reagents || ismob(target))
			user.visible_message("[SRED]<B>[user] drips something onto [target]!</B>[_S]")
			src.reagents.reaction(target,1,10) //1= TOUCH
			src.reagents.remove_any(5)
			return

		if(target.reagents.total_volume >= target.reagents.maximum_volume)
			user << "[SRED][target] is full.[_S]"
			return

		if(!target.is_open_container() && !ismob(target) && !istype(target,/obj/item/weapon/rc/food))
			user << "[SRED]You cannot directly fill this object.[_S]"
			return

		spawn(5) src.reagents.trans_to(target, 5)
		var/amt = istype(target,/obj/item/weapon/rc/glass/pot) ? 75 : 5
		user << "[SBLU]You transfer [amt]mL to [target].[_S]"
	else	user << "[SRED][src] is empty.[_S]"
	return

/*VEGETABLE OIL*/
/obj/item/weapon/rc/ketchup/vegoil
	name = "vegetable oil"
	icon = 'icons/obj/food.dmi'
	icon_state = "vegoil"
	desc = "Rich in fats, be mindful of the amount you use for dietary needs."
	chemicals_to_add = list("oil"=30)

/*OTHER FOODS*/
/obj/item/weapon/storage/gum
	name = "Xylenol Chewing Gum"
	icon = 'icons/obj/food.dmi'
	icon_state = "xylenol"
	desc = "Healthier than GASTER, which your classmates seem to prefer."
	can_hold = list("/obj/item/clothing/mask/gum")
	can_hold_only = 1
	New()
		..()
		for(var/i = 1 to 6)
			var/obj/G = new/obj/item/clothing/mask/gum(src)
			G.icon = 'icons/obj/food.dmi'
			G.desc = "You remember the taste used to last longer. How long ago was that?"

/obj/item/weapon/storage/oreos
	name = "Matcha Ice Cream Flavoured Oreos"
	icon = 'icons/obj/food.dmi'
	icon_state = "oreos"
	desc = "Well worth the cavities."
	can_hold = list("/obj/item/weapon/rc/food/snacks/oreo")
	can_hold_only = 1
	New()
		..()
		for(var/i = 1 to 6)	new /obj/item/weapon/rc/food/snacks/oreo(src)

/obj/item/weapon/rc/food/snacks/
	hitsound = list('sound/jbsounds/atk_tap.ogg')

	pooky
		name = "pooky stick"
		desc = "The sweetest way to steal a kiss from that special someone."
		icon_state = "pookystick"
		amount = 1
		slot_flags = SLOT_EARS|SLOT_FACE

	oreo
		name = "oreo cookie"
		desc = "A Podunk favourite."
		icon_state = "oreo"
		amount = 1
		hashiable = 1.0

	senbei
		name = "Senbei"
		icon_state = "senbei"
		amount = 10
		desc = "Salty goodness in a bag! Wash your hands to make sure it stays there."
		hashiable = 1.0

	meiji
		name = "Meiji Black Chocolate"
		icon_state = "meiji"
		item_state = "chocolate"
		desc = "Enough sugar to kill an animal; enough to make life worthwhile."

	kitkat
		name = "Matcha Kit-Kat"
		icon_state = "kitkat"
		item_state = "chocolate"
		amount = 3
		desc = "Enough sugar to kill an animal; enough to make life worthwhile."


//Drinks
/obj/item/weapon/rc/food/drinks/coffee
	name = "UCC Coffee"
	icon_state = "coffee"
	item_state = "coffee"
	desc = "Regular coffee, but worse. It's exactly what you need."
	dropsound = list('sound/jbsounds/drop_tin.ogg')
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')
	reagent_size_initial = 50
	chemicals_to_add = list("coffee"=30)

	boss
		name = "BOSS Coffee"
		icon_state = "boss"
		item_state = "coffeeB"
		desc = "It's definitely just the name."

	pyre
		name = "PYRE Coffee"
		icon_state = "pyre"
		item_state = "coffeeP"
		desc = "Your lips feel like burning up with each swig."

	jyogia
		name = "JYOGIA Coffee"
		icon_state = "jyogia"
		item_state = "coffeeJ"
		desc = "It's the famous \'Emerald Mountain Blend\'.. Whatever that entails."

/obj/item/weapon/rc/food/drinks/cola
	name = "Coco-Cola"
	icon_state = "cococola"
	item_state = "soda"
	desc = "Sweet flavour pairs excellently with something salty."
	dropsound = list('sound/jbsounds/drop_tin.ogg')
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')
	reagent_size_initial = 50
	chemicals_to_add = list("cola"=25)

	dkpepper
		name = "Doktor Pepper"
		icon_state = "dkpepper"
		item_state = "sodaD"
		desc = "Definitely not what the doctor ordered."

	panta
		name = "Grape Panta"
		icon_state = "panta"
		item_state = "sodaP"
		desc = "Can never go wrong with grape."

	yebichu
		name = "Yebichu Traditional Brew"
		icon_state = "yebichu"
		item_state = "sodaCC"
		desc = "This doesn't look like coffee..."
		chemicals_to_add = list("beer"=25)

	melon
		name = "Sangaria Melon Soda"
		icon_state = "melonsoda"
		item_state = "sodaU"
		desc = "This drink holds a delicious secret, but you'll never know the full scoop."

	bepsi
		name = "Bepsi"
		icon_state = "bepsi"
		item_state = "sodaB"
		desc = "You've got so little left to live, why not take what Bepsi's got to give?"

	nineup
		name = "9 Up"
		icon_state = "9up"
		item_state = "sodaU"
		desc = "A one way ticket up to cloud nine."

	cclemon
		name = "C.C. Lemon"
		icon_state = "cclemon"
		item_state = "sodaCC"
		desc = "Enough Vitamin C to be branded as healthy, nevermind the amount of sugar."

	calpis
		name = "Calpis"
		icon_state = "calpis"
		item_state = "sodaC"
		desc = "White and milky but thankfully not bitter."

	mitsuya
		name = "Mitsuya Cider"
		icon_state = "mitsuya"
		item_state = "sodaC"
		desc = "Clear and natural, you'll never want to give it up!"

	pukari
		name = "Pukari Sweat"
		icon_state = "pukari"
		item_state = "sodaC"
		desc = "The perfect refresher preferred by the swimming club."
		dropsound = list('sound/jbsounds/drop_plastic.ogg')
		hitsound = list('sound/jbsounds/atk_soft1.ogg','sound/jbsounds/atk_soft2.ogg','sound/jbsounds/atk_soft3.ogg')

	ramune
		name = "Ramune Drink"
		icon_state = "ramune0"
		item_state = "ramune"
		desc = "The ideal bludgeoning tool if you could just bring yourself to it."
		dropsound = list('sound/jbsounds/drop_glass.ogg')
		hitsound = list('sound/effects/Glasshit.ogg')

		throwforce = 8.0

		New()
			..()
			var/flavor = rand(0,4)
			icon_state = "ramune[flavor]"
			if(istype(src.loc,/obj/vending))	return
			switch(flavor)
				if(1)	name += " Strawberry Flavour"
				if(2)	name += " Blueberry Flavour"
				if(3)	name += " Melon Flavour"
				if(4)	name += " Hello Kitty Flavour"

// COOKING
/obj/item/weapon/storage/nori
	name = "nori pack"
	icon = 'icons/obj/food.dmi'
	icon_state = "noripack"
	desc = "Supposedly, these produce the air you breathe. Shame they're so delicious."
	w_class = 3
	can_hold = list("/obj/item/weapon/rc/food/snacks/nori")
	can_hold_only = 1
	New()
		..()
		for(var/i = 1 to 7) new/obj/item/weapon/rc/food/snacks/nori(src)

/*RICE BAG*/
/obj/item/weapon/storage/rice
	name = "rice bag"
	icon = 'icons/obj/food.dmi'
	icon_state = "ricebag"
	desc = "The only little white seeds you should be consuming."
	w_class = 3
	can_hold = list("/obj/item/weapon/rc/food/snacks/rice")
	can_hold_only = 1
	New()
		..()
		for(var/i = 1 to 7) new/obj/item/weapon/rc/food/snacks/rice(src)

/*EGG CARTON*/
/obj/item/weapon/storage/eggs
	name = "egg carton"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "eggs"
	desc = "Good things come in dozens. Or half."
	w_class = 3
	can_hold = list("/obj/item/weapon/rc/food/snacks/egg")
	can_hold_only = 1
	New()
		..()
		for(var/i = 1 to 6) new/obj/item/weapon/rc/food/snacks/egg(src)


/*NASU*/
/obj/item/weapon/rc/food/snacks/nasu
	name = "Nasu"
	desc = "Picked from the purple side of the green pasture."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "nasu"
	reagent_size_initial = 15
	chemicals_to_add = list("green_element"=15)

	attackby(obj/item/I as obj, mob/user as mob)
		if (I.force && (I.attack_type == "CUT" || I.attack_type == "BLADE"))
			playsound(user.loc, 'sound/jbsounds/scissors_cut.ogg', 60)
			user << "[SGRN]You cut \icon[src] [src].[_S]"
			new/obj/item/weapon/rc/food/snacks/tempura(get_turf(src))
			src.amount--
			if(!src.amount)
				user.drop_from_slot(src)
				del(src)
		else ..()

/obj/item/weapon/rc/food/snacks/rice
	name = "handful of rice"
	icon_state = "rice"
	item_state = "egg"
	desc = "The greatest gift received from China!"
	amount = 2.0
	w_class = 2.0
	var/boiled = 0.0

/obj/item/weapon/rc/food/snacks/rice/attack_self(mob/user as mob)
	icon_state = (icon_state == "rice") ? "riceball" : "rice"
	name = "[boiled ? "cooked " : ""][(icon_state == "rice") ? "handful of rice" : "ball of rice"]"
	user << "[SBLU]You [(icon_state == "rice") ? "crush" : "shape"] the rice [(icon_state == "rice") ? "" : "into a "]ball.[_S]"
	return

/obj/item/weapon/rc/food/snacks/rice/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/rc/food/snacks/nori) && src.icon_state == "riceball" && ishuman(user))
		if(I.contents.len || I.icon_state != "nori")
			user << "[SMAG]I better empty [I] first.[_S]"
			return
		if(!src.boiled)
			user << "[SMAG]I should cook the [src.name]. No one would eat something this hard.[_S]"
			return
		var/mob/living/carbon/human/H = user
		H.drop_from_slot(I)
		del(I)
		H.drop_from_slot(src)
		user << "[SBLU]You make an <B>onigiri</B>.[_S]"
		new/obj/item/weapon/rc/food/snacks/onigiri(H.loc).attack_hand(H)
		del(src)
		return
	else if (istype(I,/obj/item/weapon/rc/food/snacks/sashimi) && src.icon_state == "riceball" && ishuman(user))
		if(!src.boiled)
			user << "[SMAG]I should cook the [src.name]. No one would eat something this hard.[_S]"
			return
		var/mob/living/carbon/human/H = user
		H.drop_from_slot(I)
		del(I)
		H.drop_from_slot(src)
		user << "[SBLU]You make a <B>nigiri sushi</B>.[_S]"
		new/obj/item/weapon/rc/food/snacks/nigiri(H.loc).attack_hand(H)
		del(src)
		return
	..()

/obj/item/weapon/rc/food/snacks/nori
	name = "sheet of nori"
	icon_state = "nori"
	desc = "The ideal salty wrapping for maritime or grain confectionaries."
	amount = 1
	w_class = 1.0
	hashiable = 1.0
	var/obj/item/weapon/rc/food/snacks/rice/holding_rice = null
	var/obj/item/weapon/rc/food/holding_fish = null

	proc/update_icon()
		if(icon_state != "rolled_nori")	icon_state = "nori[holding_rice ? "R" : ""][holding_fish ? "F" : ""]"
		return

/obj/item/weapon/rc/food/snacks/nori/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/rc/food/snacks/rice))
		if(src.holding_rice)
			user << "[SRED]There's already \icon[src.holding_rice] \a [src.holding_rice] in [src].[_S]"
			return
		if(src.icon_state == "rolled_nori")	return
		var/obj/item/weapon/rc/food/snacks/rice/RC = I
		if(!RC.boiled)
			user << "[SMAG]I should cook the [RC.name]. No one would eat something this hard.[_S]"
			return
		var/mob/living/carbon/human/H = user
		H.drop_from_slot(I)
		I.loc = src
		src.holding_rice = I
		user << "[SGRN]You put \icon[I] [I] in \icon[src] [src].[_S]"
		src.update_icon()
		return
	else if (istype(I,/obj/item/weapon/rc/food/snacks/sashimi))
		if(src.holding_fish)
			user << "[SRED]There's already \icon[src.holding_fish] \a [src.holding_fish] in [src].[_S]"
			return
		if(src.icon_state == "rolled_nori")	return
		var/mob/living/carbon/human/H = user
		H.drop_from_slot(I)
		I.loc = src
		src.holding_fish = I
		user << "[SGRN]You put \icon[I] [I] in \icon[src] [src].[_S]"
		src.update_icon()
		return
	else if (src.icon_state == "rolled_nori" && I.force && (I.attack_type == "CUT" || I.attack_type == "BLADE"))
		playsound(user.loc, 'sound/jbsounds/scissors_cut.ogg', 60)
		user << "[SGRN]You cut \icon[src] [src] into 4 <B>Sushi Makis</B>.[_S]"
		user.drop_from_slot(src)
		var/turf/T = get_turf(src)
		for(var/i = 1 to 5)
			var/obj/O = new/obj/item/weapon/rc/food/snacks/sushi(T)
			O.set_pix_x_y( rand(-6,4), rand(-4,6) )
		del(src)
	..()

/obj/item/weapon/rc/food/snacks/nori/attack_self(mob/user as mob)
	if(src.icon_state == "rolled_nori")	return
	var/list/L = list()
	if(holding_rice)	L += "Remove Rice"
	if(holding_fish)	L += "Remove Fish"
	if(holding_rice && holding_fish)	L += list("Roll into Cylinder", "Roll into Cone")

	if(L.len)
		var/choice = input(user, "What will you do with it?", "Sheet of Nori", null) as null|anything in L
		var/obj/item/I
		switch(choice)
			if("Remove Rice")
				I = src.holding_rice
				src.holding_rice = null
			if("Remove Fish")
				I = src.holding_fish
				src.holding_fish = null
			if("Roll into Cylinder")
				src.name = "rolled nori"
				src.icon_state = "rolled_nori"
				user << "[SGRN]You roll \icon[src] [src] into a cylinder.[_S]"
			if("Roll into Cone")
				user << "[SGRN]You roll \icon[src] [src] into a <B>Temaki</B>.[_S]"
				user.drop_from_slot(src)
				new/obj/item/weapon/rc/food/snacks/temaki(user.loc).attack_hand(user)
				del(src)

		if(I && isobj(I) && I.loc == src && (choice == "Remove Rice" || choice == "Remove Fish"))
			I.loc = user.loc
			user << "[SRED]You take out \icon[I] [I] from \icon[src] [src].[_S]"
			if (iscarbon(user) && ((user.hand && !user.r_hand) || (!user.hand && !user.l_hand)))
				var/mob/living/carbon/C = user
				C.swap_hand()
				I.attack_hand(C)
				C.swap_hand()

	src.update_icon()
	return

/obj/item/weapon/rc/food/snacks/onigiri
	name = "jelly filled donut"
	icon_state = "onigiri"
	item_state = "egg"
	desc = "This looks just like rice clumped together."
	amount = 3
	w_class = 1.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/nigiri
	name = "nigiri"
	icon_state = "nigiri"
	item_state = "salmon"
	desc = "The slightly bloody fish on a bed of white rice reminds you of the nurse's."
	amount = 1
	w_class = 2.0
	hashiable = 1.0

	attackby(obj/item/I as obj, mob/user as mob)
		if (istype(I,/obj/item/weapon/rc/food/snacks/nori) && src.icon_state == "nigiri")
			if(I.contents.len || I.icon_state != "nori")
				user << "[SMAG]I better empty [I] first.[_S]"
				return
			user << "[SBLU]You wrap \icon[I] <B>[I]</B> around [src].[_S]"
			src.icon_state = "nigiri2"
			var/mob/living/carbon/human/H = user
			H.drop_from_slot(I)
			del(I)
			return
		..()

/obj/item/weapon/rc/food/snacks/temaki
	name = "temaki"
	icon_state = "temaki"
	item_state = "nori"
	desc = "That heavy-set classmate of yours sneaks some of these."
	amount = 5
	w_class = 3.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/sashimi
	name = "sashimi strip"
	icon_state = "salmonC"
	item_state = "salmon"
	desc = "So scrumptious, you'll want to take one in each hand."
	amount = 1
	w_class = 2.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/tempura
	name = "nasu slices"
	icon_state = "tempura"
	desc = "I don't think I want to eat this raw."
	amount = 1
	w_class = 1.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/sushi
	name = "sushi"
	icon_state = "makisushi"
	item_state = "nori"
	desc = "Thinly sliced rolls safe for all ages and genders."
	amount = 1
	w_class = 1.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/begghalf
	name = "boiled egg"
	icon_state = "boiledegg3"
	item_state = "egg"
	desc = "You want to pop this into your mouth so fast the other students will ask where did it go!"
	amount = 1
	w_class = 1.0
	hashiable = 1.0

/obj/item/weapon/rc/food/snacks/ramen
	name = "dry ramen"
	icon_state = "dryramen"
	desc = "Keep your grades up or you'll have to get used to eating it like this..."
	amount = 5
	w_class = 3.0
	var/obj/item/weapon/rc/food/holding_egg
	var/obj/item/weapon/rc/food/holding_nori
	var/obj/item/weapon/rc/food/holding_meat

/obj/item/weapon/rc/food/snacks/ramen/attackby(obj/item/I as obj, mob/user as mob)
	if(src.icon_state != "ramen")	return

	var/item_type
	if (istype(I,/obj/item/weapon/rc/food/snacks/begghalf))
		if(src.holding_egg)
			user << "[SRED]There's already \icon[src.holding_egg] \a [src.holding_egg] in [src].[_S]"
			return
		item_type = "egg"

	else if (istype(I,/obj/item/weapon/rc/food/snacks/nori) && I.icon_state == "nori")
		if(src.holding_nori)
			user << "[SRED]There's already \icon[src.holding_nori] \a [src.holding_nori] in [src].[_S]"
			return
		item_type = "nori"

	else if (istype(I,/obj/item/weapon/rc/food/snacks/sashimi))
		if(src.holding_meat)
			user << "[SRED]There's already \icon[src.holding_meat] \a [src.holding_meat] in [src].[_S]"
			return
		item_type = "meat"


	if(item_type && ishuman(user))
		var/mob/living/carbon/human/H = user
		H.drop_from_slot(I)
		I.loc = src
		switch(item_type)
			if("egg")	src.holding_egg  = I
			if("nori")	src.holding_nori = I
			if("meat")	src.holding_meat = I
		src.overlays += icon(src.icon, "o_[item_type]")
		user << "[SGRN]You put \icon[I] [I] in \icon[src] [src].[_S]"

	..()

/obj/item/weapon/rc/food/snacks/humanmeat/fish
	name = "salmon"
	icon_state = "salmon"
	item_state = "salmon"
	desc = "Extremely fresh; potential to twitch when poked."
	amount = 3
	w_class = 3.0
	hashiable = 1.0

	attackby(obj/item/I as obj, mob/user as mob)
		if (I.force && (I.attack_type == "CUT" || I.attack_type == "BLADE"))
			src.amount--
			playsound(user.loc, 'sound/jbsounds/scissors_cut.ogg', 60)
			user << "[SGRN]You cut \icon[src] [src] into a <B>Sashimi Strip</B>.[_S]"
			var/obj/item/T = new/obj/item/weapon/rc/food/snacks/sashimi(get_turf(src))
			if(src.icon_state == "salmon2")	T.name = "cooked sashimi strip"
			T.icon_state = "[src.icon_state]C"
			T.set_pix_x_y( rand(-6,4), rand(-4,6) )
			if(!src.amount)
				user.drop_from_slot(src)
				del(src)
		else ..()

/obj/item/weapon/rc/food/snacks/egg
	name = "egg"
	desc = "The origin of life without the other half."
	icon_state = "egg"
	amount = 1.0

	throw_impact(atom/hit_atom)
		..()
		if(icon_state != "egg")	return
		var/turf/T = get_turf(src)
		if(isturf(hit_atom) && hit_atom.icon_state == "wall2")	T = hit_atom
		new/obj/decal/cleanable/egg_smudge(T)
		if(ismob(hit_atom))
			var/mob/M = hit_atom
			src.visible_message("[SRED]The egg breaks on [chaticon(M)]'s face![_S]")
		else				src.visible_message("[SRED]The \icon[src] egg breaks.[_S]")
		del(src)

	attack_self(mob/user as mob)
		if(!(icon_state == "boiledegg" && name == "boiled egg"))	return
		user << "[SGRN]You remove the shell from \icon[src] <B>[src]</B>.[_S]"
		src.icon_state = "boiledegg2"
		src.desc = "You want to pop this into your mouth so fast the other students will ask where did it go!"
		return

	attackby(obj/item/I as obj, mob/user as mob)
		if (src.icon_state == "boiledegg2" && I.force && (I.attack_type == "CUT" || I.attack_type == "BLADE"))
			playsound(user.loc, 'sound/jbsounds/scissors_cut.ogg', 60)
			user << "[SGRN]You cut \icon[src] <B>[src]</B> in half.[_S]"
			user.drop_from_slot(src)
			var/turf/T = get_turf(src)
			for(var/i = 1 to 2)
				var/obj/O = new/obj/item/weapon/rc/food/snacks/begghalf(T)
				O.set_pix_x_y( rand(-6,4), rand(-4,6) )
			del(src)
		..()


/*stove*/
/obj/item/weapon/rc/glass/pot
	name = "cooking pot"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pot"
	item_state = "pot"
	desc = "Stainless steel to make a meal. Potential brew for a stew."
	attack_type = "BLUNT"
	force = 4.0
	w_class = 4.0
	hitsound = list('sound/jbsounds/metal2.ogg','sound/jbsounds/hammer3.ogg','sound/jbsounds/hammer4.ogg')
	dropsound = list('sound/jbsounds/drop_pot1.ogg','sound/jbsounds/drop_pot2.ogg')
	var/temp = T20C

/obj/item/weapon/rc/glass/pot/attack_self(mob/user as mob)
	var/list/L = list()
	for(var/obj/item/I in src.contents)	L["Remove [I.name]"] = I

	var/choice = input(user, "What will you do with it?", "Pot", null) as null|anything in L
	if(choice)
		if(!isobj(L[choice]) || !iscarbon(user))	return
		var/obj/item/O = L[choice]
		var/mob/living/carbon/C = user
		O.loc = user.loc

		if ((C.hand && !C.r_hand) || (!C.hand && !C.l_hand))
			C.swap_hand()
			O.attack_hand(C)
			C.swap_hand()
	return

/obj/item/weapon/rc/glass/pot/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/rc/food/snacks/egg) || istype(I,/obj/item/weapon/rc/food/snacks/rice) || \
	istype(I,/obj/item/weapon/rc/food/snacks/humanmeat) || istype(I,/obj/item/weapon/rc/food/snacks/ramen) || \
	istype(I,/obj/item/weapon/rc/food/snacks/tempura))
		if(src.contents.len >= 4)
			user.visible_message("[SRED]It's too full.[_S]")
			return
		if(I.dropsound.len)	playsound(user.loc, pick(I.dropsound), 50)
		user.drop_from_slot(I)
		I.loc = src
		user.visible_message("[SBLU][chaticon(user)] puts \icon[I] [I] in \icon[src] [src].[_S]")
		return
	..()

/obj/item/weapon/rc/glass/pot/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if((src.temp - T0C) > 50 && src.reagents && src.reagents.total_volume && ishuman(M) && user.a_intent == "hurt")
		var/mob/living/carbon/human/H = M
		var/dmg = floor((src.reagents.total_volume / rand(8,10)) * ((src.temp-T0C) / rand(12,18)))
		user.visible_message("[SRED]<I>[chaticon(user)] scalds [chaticon(H)]!</I>[_S]")
		if (istype(H.organs["head"], /datum/organ/external))
			var/datum/organ/external/temp = H.organs["head"]
			temp.take_damage(0, dmg)
		H.UpdateDamageIcon()
		H.updatehealth()
	..()


/obj/item/weapon/rc/glass/pot/pan
	name = "frying pan"
	icon_state = "pan"
	item_state = "pan"
	desc = "This devastating weapon has a hidden cooking function as well."
	force = 3.0
	w_class = 3.0
	reagent_size_initial = 10


/obj/machinery/stove
	name = "cooktop"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "countertopstove"
	desc = "If you need to test the heat, use the BACK of your hand. Or someone else's."
	anchored = 1.0
	density = 1
	var/obj/item/weapon/rc/glass/pot/holding_pot = null
	var/heat = 0.0

/obj/machinery/stove/attackby(var/obj/item/weapon/O as obj, var/mob/user as mob)
	if (istype(O,/obj/item/weapon/rc/glass/pot) && O.reagents)
		if(holding_pot)
			user << "[SRED]There's already a [holding_pot.name] there.[_S]"
			return
		if(O.reagents)
			if(O.reagents.reagent_list.len > 1)
				user << "[SRED]There are too many mixed fluids. You wouldn't want to make a mess.[_S]"
				return
		user.visible_message("[SBLU][chaticon(user)] puts \icon[O] <B>[O]</B> on [src].[_S]")
		if(O.dropsound.len)	playsound(user.loc, pick(O.dropsound), 65)
		user.drop_from_slot(O)
		O.loc = src
		holding_pot = O

		var/image/I = image(O.icon, src, O.icon_state, 5, SOUTH)
		I.pixel_y = 12
		I.pixel_x = 2
		src.overlays += I
	else if(istype(O, /obj/item/clothing/mask/cigarette) && src.heat)
		var/obj/item/clothing/mask/cigarette/C = O
		if(!C.lit)
			user.visible_message("[SBLU][chaticon(user)] lights [chaticon(C)] on [src].[_S]")
			C.ignite(user)
	else if( ( istype(O,/obj/item/weapon/rc/food/snacks/egg) || istype(O,/obj/item/weapon/rc/food/snacks/rice) || \
	istype(O,/obj/item/weapon/rc/food/snacks/humanmeat) || istype(O,/obj/item/weapon/rc/food/snacks/ramen) || \
	istype(O,/obj/item/weapon/rc/food/snacks/tempura) ) && src.holding_pot)
		return src.holding_pot.attackby(O, user)
	else if(isgrab(O))
		var/obj/item/weapon/grab/G = O
		if(G.affecting && ishuman(G.affecting))
			var/mob/living/carbon/human/H = G.affecting
			if (istype(H.organs["head"], /datum/organ/external))
				var/datum/organ/external/temp = H.organs["head"]
				if(!src.heat)
					temp.take_damage(rand(4,9) - floor(rand(1,H.get_stat("HT")) / 3.5))
					H.visible_message("[SRED][chaticon(G.assailant)] slams [chaticon(H)]'s head on [src]![_S]")
					playsound(src.loc, "slam", 65)
				else
					temp.take_damage(0,rand(2,src.heat))
					H.visible_message("[SRED][chaticon(G.assailant)] burns [chaticon(H)]'s face on [src]![_S]")
					playsound(src.loc, 'sound/jbsounds/lighter_cigarette.ogg', 100, 1)
					playsound(src.loc, 'sound/jbsounds/stove_fire.ogg', 70, 1)
				H.loc = get_step(src, SOUTH)
			H.UpdateDamageIcon()
			H.updatehealth()
	else return src.attack_hand(user)

/obj/machinery/stove/attack_hand(mob/user as mob)
	if(!holding_pot)
		user << "[SMAG]I better put something on it first.[_S]"
		return
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.machine = src
		var/dat = "<HTML><HEAD><STYLE>body{text-align:center;}div{color:blue;}</STYLE></HEAD><BODY>"
		dat += "<DIV><FONT COLOR=BLACK><B>Heat</B></FONT><BR>"
		dat += (heat == 10 ? "High"		   : "<A style='COLOR:#FF0000' HREF='byond://?src=\ref[src];heat=10'>High</A>") + " - "
		dat += (heat == 8  ? "Medium High" : "<A style='COLOR:#DF2000' HREF='byond://?src=\ref[src];heat=8' >Medium High</A>") + " - "
		dat += (heat == 6  ? "Medium"	   : "<A style='COLOR:#C04000' HREF='byond://?src=\ref[src];heat=6' >Medium</A>") + " - "
		dat += (heat == 4  ? "Medium Low"  : "<A style='COLOR:#A06000' HREF='byond://?src=\ref[src];heat=4' >Medium Low</A>") + " - "
		dat += (heat == 2  ? "Low"		   : "<A style='COLOR:#20DF00' HREF='byond://?src=\ref[src];heat=2' >Low</A>") + " - "
		dat += (heat == 0  ? "Off"		   : "<A style='COLOR:#00FF00' HREF='byond://?src=\ref[src];heat=0' >Off</A>") + "</DIV><BR>"
		dat += "<HR>"
		if(holding_pot)
			var/M = holding_pot.reagents.get_master_reagent_name()
			var/N = holding_pot.temp - T0C
			switch(floor(N))
				if(-INFINITY to 0)	N = "freezing"
				if(1  to 10)		N = "cold"
				if(11 to 15)		N = "cool"
				if(16 to 25)		N = "normal"
				if(26 to 30)		N = "lukewarm"
				if(31 to 40)		N = "warm"
				if(41 to 50)		N = "hot"
				if(51 to 70)		N = "very hot"
				if(71 to 90)		N = "scalding hot"
				if(91 to 120)		N = "boiling hot"
				if(121 to INFINITY)	N = "dangerously hot"
			dat += "The <B><A HREF='byond://?src=\ref[src];r=1'>[holding_pot.name]</A></B> holds \
			[M ? "[holding_pot.reagents.total_volume*15]mL of [M]" : "no liquids"].<BR>"
			dat += "It feels [N].<BR><BR>"
			if(holding_pot.contents.len)
				dat += "It contains:<BR>"
				for(var/obj/item/I in holding_pot.contents)	dat += "<I>[capitalize(I.name)]</I><BR>"
			else
				dat += "It's empty."
		dat += "</CENTER></BODY></HTML>"
		H << browse(dat, "window=stove")
		onclose(H, "stove")
	return

/obj/machinery/stove/Topic(href, href_list)
	..()
	if (!src || usr.stat || usr.restrained() || get_dist(src,usr) > 1 || !istype(src.loc, /turf) || !ishuman(usr))	return

	var/mob/M = usr
	if (href_list["heat"])
		var/num = text2num(href_list["heat"])
		if(!heat && num)
			M.visible_message("[SRED][chaticon(M)] turns on [src].[_S]")
			playsound(M.loc, 'sound/jbsounds/stove_turnon.ogg', 90)
		else if(heat && !num)
			M.visible_message("[SGRN][chaticon(M)] turns off [src].[_S]")
			playsound(M.loc, 'sound/jbsounds/stove_fire.ogg', 10)
		else if(heat && num)
			M.visible_message("[SBLU][chaticon(M)] [num > heat ? "raises" : "lowers"] the fire.[_S]")
			playsound(M.loc, 'sound/jbsounds/stove_fire.ogg', num*4)
		src.heat = num
	else if (href_list["r"])
		var/obj/item/I = M.equipped()
		if(I)
			if(istype(I,/obj/item/weapon/rc/glass))		I.afterattack(src.holding_pot, M, 0)
			else										src.holding_pot.attackby(I, M)
		else
			if(src.heat)
				M << "[SMAG]I should turn [src] off first.[_S]"
				return
			M.visible_message("[SBLU][chaticon(M)] removes <B>[src.holding_pot.name]</B> from [src].[_S]")
			src.holding_pot.loc = src.loc
			if(!M.equipped())	src.holding_pot.attack_hand(M)
			src.holding_pot = null
			src.overlays.Cut()
			for(var/mob/MOB in viewers(1, src))
				if ((MOB.client && MOB.machine == src))
					MOB << browse(null, "window=stove")
					MOB.machine = null
			return
	src.attack_hand(usr)
	return

/obj/machinery/stove/process()
	if(holding_pot && heat)	playsound(src.loc, 'sound/jbsounds/stove_process.ogg', 65)
	if(src.overlays)
		src.overlays.Cut()
		if(src.holding_pot)
			var/image/I = image(src.holding_pot,layer=5)
			I.pixel_y = 12
			I.pixel_x = 2
			src.overlays += I
		if(src.heat)		src.overlays += image('icons/obj/JB_objs.dmi',src,"stovefire",12)

	if(holding_pot && prob(60))
		if(!heat)	src.holding_pot.temp -= (src.holding_pot.temp > T20C+6) ? rand(1,4)/rand(3,6) : 0
		else		src.holding_pot.temp += rand(0,heat)/rand(3,6)
		if(src.holding_pot.temp >= T0C + 150)
			playsound(src.loc, 'sound/jbsounds/boom1.ogg', 80, gs=1)
			src.visible_message("[SRED]<B><I>The \icon[src.holding_pot] [src.holding_pot.name] suddenly explodes!</I></B>[_S]")
			for(var/turf/T in range(3,src))
				var/dist = get_dist(src,T)
				var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=5)
				spawn(dist)
					T.overlays+=I
					spawn(dist+10)	T.overlays-=I

			for(var/mob/living/carbon/human/H in range(3,src))
				if(H.client && H.machine == src)
					H << browse(null, "window=stove")
					H.machine = null

				var/d = get_dist(H.loc,src)
				if(d < 1) d = 1
				H.paralysis += 30
				H.oxyloss += 30/d
				var/organ = H.organs[ran_zone("head")]
				if (organ && istype(organ, /datum/organ/external))
					var/datum/organ/external/temp = organ
					temp.take_damage(40/d,40/d)
				H.UpdateDamageIcon()
				H.updatehealth()
			del(src.holding_pot)
			src.holding_pot = null
			return
		if(holding_pot.reagents.get_reagent_amount("water") >= 25 && (holding_pot.temp - T0C > 90) && prob(25))
			for(var/obj/item/weapon/rc/food/snacks/egg/E in src.holding_pot)
				if(E.icon_state == "boiledegg" || E.name == "boiled egg" || prob(90))	continue
				E.name = "boiled egg"
				E.icon_state = "boiledegg"
				E.desc = "The junior detectives tonight wish they could be as hardboiled."
				src.visible_message("[SGRN]The <B>egg</B> turns into a <B>[E.name]</B>.[_S]")
				return
			for(var/obj/item/weapon/rc/food/snacks/rice/R in src.holding_pot)
				if(R.boiled || prob(80))	continue
				src.visible_message("[SGRN]The \icon[R] <B>[R.name]</B> seems noticeably softer.[_S]")
				R.name = "cooked [R.name]"
				R.desc = "No meal feels complete without this Gohan."
				R.boiled = 1
				playsound(src.loc, 'sound/jbsounds/stove_boil.ogg', 60)
				return
			for(var/obj/item/weapon/rc/food/snacks/ramen/A in src.holding_pot)
				if(A.icon_state == "ramen" || prob(95))	continue
				src.visible_message("[SGRN]The \icon[A] <B>[A.name]</B> seems noticeably softer.[_S]")
				A.name = "cooked ramen"
				A.icon_state = "ramen"
				A.desc = "It's been properly cooked."
				A.hashiable = 1.0
				playsound(src.loc, 'sound/jbsounds/stove_boil.ogg', 60)
				return
		else if (holding_pot.reagents.get_reagent_amount("oil") >= 10 && (holding_pot.temp - T0C > 90) && prob(35))
			for(var/obj/item/weapon/rc/food/snacks/egg/E in src.holding_pot)
				if(E.icon_state != "egg" || E.name != "egg" || prob(90))	continue
				E.name = "fried egg"
				E.icon_state = "friedegg"
				E.desc = "Since no one here's showing their sunny side, these'll have to do."
				E.hashiable = 1.0
				src.visible_message("[SGRN]The \icon[E] <B>egg</B> starts sizzling.[_S]")
				playsound(src.loc, 'sound/jbsounds/stove_sizzle.ogg', 60)
				return
			for(var/obj/item/weapon/rc/food/snacks/humanmeat/H in src.holding_pot)
				if(H.icon_state == "meat2" || H.icon_state == "salmon2" || prob(90))	continue
				src.visible_message("[SGRN]The \icon[H] <B>[H.name]</B> starts sizzling.[_S]")
				H.name = "cooked [H.name]"
				H.icon_state += "2"
				H.desc = "Now with 99% less salmonella."
				playsound(src.loc, 'sound/jbsounds/stove_sizzle.ogg', 60)
				return
			for(var/obj/item/weapon/rc/food/snacks/tempura/T in src.holding_pot)
				if(T.icon_state == "tempura1" || holding_pot.reagents.get_reagent_amount("oil") < 20 || prob(90))	continue
				src.visible_message("[SGRN]The \icon[T] <B>[T.name]</B> starts sizzling.[_S]")
				T.name = "fried tempura"
				T.icon_state = "tempura1"
				T.desc = "The proper way to eat vegetables."
				T.amount = 2.0
				playsound(src.loc, 'sound/jbsounds/stove_sizzle.ogg', 60)
				return
		else if (holding_pot.reagents.get_reagent_amount("p_blood") >= 1 && (holding_pot.temp - T0C > 90) && prob(50))
			src.visible_message("[SRED]<I>The blood inside [holding_pot] sizzles and jumps away from [src]!</I>[_S]")
			playsound(src.loc, 'sound/jbsounds/parasite_scream.ogg', 100)
			holding_pot.reagents.clear_reagents()
	return


/obj/item/weapon/rc/food/snacks/banana
	name = "banana"
	icon = 'icons/obj/items.dmi'
	icon_state = "banana"
	desc = "Eat without maintaining eye contact."

	w_class = 5.0

/obj/item/weapon/rc/food/snacks/banana/HasEntered(AM as mob|obj)
	if (istype(AM, /mob/living/carbon) && icon_state == "banana_peel")
		var/mob/M = AM
		M.pulling = null
		M.visible_message("[SGRN][chaticon(M)] slips on [chaticon(src)]![_S]","[SBLU]You slipped on [chaticon(src)]![_S]")
		playsound(src.loc, 'sound/effects/slip.ogg', 50, 1, -3)
		M.Weaken(rand(2,6))
		return
	..()
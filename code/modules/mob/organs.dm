/datum/organ/proc/process()
	return

/datum/organ/proc/receive_chem(chemical as obj)
	return

/datum/organ/external/New(loc, mob/living/carbon/human/H)
	..(loc)
	if(ishuman(loc))	src.owner = loc

/datum/organ/external/proc/take_damage(brute, burn,var/damage_type="NONE",var/light=0)
	if ((brute <= 0 && burn <= 0))	return 0

	if(owner)
		var/flick_type = (brute + burn >= 10) ? "pain" : "weak_pain"
		if(burn > brute)
			if(istype(owner.loc.loc,/area/school/freezer) || istype(owner.loc,/obj/closet/fridge) || \
			(ticker && ticker.round_special == "Cold Winter" && istype(owner.loc.loc,/area/outside)))
				flick_type = "burn"
			else
				flick_type = "fire"
		flick(flick_type, owner.pain)
		if(owner.client)	owner.client.shake(ceil((brute+burn)/6))
		if(owner.hp_bar)
			owner.hp_bar.color = "#FF0000"
			animate(owner.hp_bar, color=null, time=4, easing = SINE_EASING)
		owner.denpa_up(0.001*(brute+burn), 0.25)

		var/icon/I = new/icon(owner.icon, owner.icon_state)
		I.Blend(new /icon('icons/effects/blood.dmi', "thisisfuckingstupid"),ICON_ADD)
		I.Blend(new /icon('icons/obj/JB_objs.dmi', "damage"),ICON_MULTIPLY)
		I.Blend(new /icon(owner.icon, owner.icon_state),ICON_UNDERLAY)
		var/image/I2 = image(I,layer=MOB_LAYER)
		I2.name = "dmg_overlay"
		owner.overlays += I2
		spawn(4)
			owner.overlays -= I2
			del(I)
			del(I2)

	var/dmg_reduce = 0.0
	for(var/obj/item/clothing/I in list(owner.wear_suit, owner.w_uniform, owner.head, owner.trousers))
		if(I.armor_rating && I.max_dmg_redu && (src.name in I.covered_body_parts))	dmg_reduce += floor(I.armor_rating*rand(1,I.max_dmg_redu))
	brute = max(brute - dmg_reduce, 1)

	src.brute_dam += brute
	src.burn_dam += burn

	if(light)
		src.light_bruises += brute
		src.light_burns += burn

	if (brute_dam+burn_dam >= max_damage && prob(brute_dam+burn_dam+2) && (damage_type == "BLADE" || damage_type == "CUT"))
		if (name == "head" && owner && owner.mind && owner.mind.special_role == "Ghoul")	return
		droplimb(name)

	return src.update_icon()

//Handles dismemberment
/datum/organ/external/proc/droplimb(var/body_part = "")
	if(owner.organs[body_part])
		var/obj/organ
		var/body_part_2
		if(name != "chest" && name != "groin")
			owner.organs.Remove(body_part)
			owner.organs_bleeding.Remove(body_part)
			owner.organs_written.Remove(body_part)
		switch(body_part)
			if("head")
				body_part_2 = "chest"
				organ= new /obj/item/weapon/organ/head(owner.loc, owner)
				if (!(owner && owner.mind && (owner.mind.special_role == "Parasite" || owner.mind.special_role == "Parasite Hunter")))
					owner.death()
				for (var/obj/item/thing in list(owner.glasses, owner.head, owner.ears, owner.wear_mask))
					if (thing)
						owner.drop_from_slot(thing)
						step(thing,pick(cardinal))
			if("r_arm")
				body_part_2 = "chest"
				organ= new /obj/item/weapon/organ/r_arm(owner.loc, owner)
				droplimb("r_hand")
			if("l_arm")
				body_part_2 = "chest"
				organ= new /obj/item/weapon/organ/l_arm(owner.loc, owner)
				droplimb("l_hand")
			if("r_leg")
				body_part_2 = "groin"
				organ= new /obj/item/weapon/organ/r_leg(owner.loc, owner)
				droplimb("r_foot")
			if("l_leg")
				body_part_2 = "groin"
				organ= new /obj/item/weapon/organ/l_leg(owner.loc, owner)
				droplimb("l_foot")
			if("r_hand")
				body_part_2 = "r_arm"
				organ= new /obj/item/weapon/organ/r_hand(owner.loc, owner)
				if (owner.r_hand)
					var/h = owner.hand
					owner.hand = 0
					owner.drop_item()
					owner.hand = h
				if (owner.r_glove)
					var/obj/item/RG = owner.r_glove
					owner.drop_from_slot(RG)
					step(RG,pick(cardinal))
			if("l_hand")
				body_part_2 = "l_arm"
				organ= new /obj/item/weapon/organ/l_hand(owner.loc, owner)
				if (owner.l_hand)
					var/h = owner.hand
					owner.hand = 1
					owner.drop_item()
					owner.hand = h
				if (owner.l_glove)
					var/obj/item/LG = owner.l_glove
					owner.drop_from_slot(LG)
					step(LG,pick(cardinal))
			if("r_foot")
				body_part_2 = "r_leg"
				organ= new /obj/item/weapon/organ/r_foot/(owner.loc, owner)
				for (var/obj/item/thing in list(owner.r_shoe, owner.r_sock))
					if (thing)
						owner.drop_from_slot(thing)
						step(thing,pick(cardinal))
			if("l_foot")
				body_part_2 = "l_leg"
				organ = new /obj/item/weapon/organ/l_foot(owner.loc, owner)
				for (var/obj/item/thing in list(owner.l_shoe, owner.l_sock))
					if (thing)
						owner.drop_from_slot(thing)
						step(thing,pick(cardinal))
			else return

		owner.visible_message("[SRED]<I><B>[owner.name]'s [parse_zone(body_part)] gets dismembered brutally!</B></I>[_S]",\
		"[SRED]<I><B>Your [parse_zone(body_part)] gets dismembered brutally!</B></I>[_S]")
		step(organ,pick(cardinal))

		if(body_part_2 && owner.organs[body_part_2] && istype(owner.organs[body_part_2],/datum/organ/external))
			var/datum/organ/external/E = owner.organs[body_part_2]
			E.bleed(50)

		owner.update_clothing()
		owner.update_body()

/mob/living/carbon/human/proc/legs_fucked()
	if (!organs["r_leg"])
		if(!organs["l_foot"] || !organs["l_leg"])	return 1 //no right leg and left foot/leg
	if (!organs["l_leg"])
		if(!organs["r_foot"] || !organs["r_leg"])	return 1 //no left leg and right foot/leg
	if (!organs["r_foot"] && !organs["l_foot"])		return 1 //no feet
	return 0

obj/item/weapon/organ
	icon = 'icons/obj/JB_clothes.dmi'
	item_state = "limb"
	hitsound = list('sound/jbsounds/drop_flesh.ogg')
	dropsound = list('sound/jbsounds/drop_flesh.ogg')

obj/item/weapon/organ/attack_hand(mob/user as mob)
	if(anchored && isturf(loc))
		user << "[SMAG][chaticon(src)] won't move off the floor.[_S]"
		return
	..()
	return

obj/item/weapon/organ/New(loc, mob/living/carbon/human/H)
	..(loc)
	if(!istype(H))	return
	if(name == "head" && gender == FEMALE)	icon_state = "head_f"

	var/icon/base = icon('icons/obj/JB_clothes.dmi')

	if (H.s_tone >= 0)	base.Blend(rgb(H.s_tone, H.s_tone, H.s_tone), ICON_ADD)
	else	base.Blend(rgb(-H.s_tone,  -H.s_tone,  -H.s_tone), ICON_SUBTRACT)

	if(istype(src, /obj/item/weapon/organ/head))
		src.name = "[H.real_name]'s head"
		if(H.h_style)
			var/icon/hair = flip_icon(new/icon('icons/mob/human_face.dmi', H.h_style, SOUTH))
			hair.Blend(H.h_color, ICON_ADD)
			base.Blend(hair, ICON_OVERLAY)

	icon = base


obj/item/weapon/organ/l_arm
	name = "left arm"
	icon_state = "l_arm"
obj/item/weapon/organ/l_foot
	name = "left foot"
	icon_state = "l_foot"
obj/item/weapon/organ/l_hand
	name = "left hand"
	icon_state = "l_hand"
	item_state = "hand"
obj/item/weapon/organ/l_leg
	name = "left leg"
	icon_state = "l_leg"
obj/item/weapon/organ/r_arm
	name = "right arm"
	icon_state = "r_arm"
obj/item/weapon/organ/r_foot
	name = "right foot"
	icon_state = "r_foot"
obj/item/weapon/organ/r_hand
	name = "right hand"
	icon_state = "r_hand"
	item_state = "hand"
obj/item/weapon/organ/r_leg
	name = "right leg"
	icon_state = "r_leg"
obj/item/weapon/organ/head
	name = "head"
	icon_state = "head_m"
	item_state = "head"

/datum/organ/external/proc/heal_damage(brute, burn)
	if (src.light_bruises)		src.light_bruises = max(0, src.light_bruises - brute)
	if (src.light_burns)		src.light_burns = max(0, src.light_burns - burn)
	src.brute_dam = max(0, src.brute_dam - brute)
	src.burn_dam = max(0, src.burn_dam - burn)
	return update_icon()


/datum/organ/external/proc/bleed(amt)
	if(amt <= 0 || !owner || !ishuman(owner))	return
	if(!src.bleeding)
		if(owner.flash)	flick("deny", owner.flash)
		playsound(owner.loc, 'sound/jbsounds/blood_dmg.ogg', 100)
		owner.visible_message("[SRED]<I>A gash opens on [chaticon(owner)]'s [parse_zone(name)]!</I>[_S]")
		owner.organs_bleeding[src.name] = src
	src.bleeding = min(src.bleeding+amt,30)
	return

/datum/organ/external/proc/bleeding(var/drag=0)
	if(bandages)
		bandages = max(0,bandages-1)
		if(!bandages)
			owner.visible_message("[SRED]<I>The bloody bandages fall off [chaticon(owner)]'s [parse_zone(name)]!</I>[_S]")
			var/obj/item/I = new/obj/item/weapon/bandages(owner.loc)
			I.name = "ripped bandage"
			I.icon_state = "bandage"
			I.desc = "Dressing of scarred glory."
			if(src.bleeding)	I.add_blood(owner)
	else
		if(owner.flash)	flick("deny2", owner.flash)
		var/dmg = (drag) ? rand(0,2) : rand(3,6)
		owner.oxyloss += dmg
		if(!drag)	owner << sound('sound/jbsounds/blood_dmg.ogg', volume=75)
		if(src.bleeding > 5 && isturf(owner.loc) && !drag)	owner.loc.add_blood(owner)

	src.bleeding--
	if(!src.bleeding)
		owner << "[SGRN]<I><B>Your [parse_zone(name)] stops bleeding.</B></I>[_S]"
		owner.organs_bleeding.Remove(src.name)
	return

/obj/item/weapon/bandages
	name = "medical bandages"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bandages"
	desc = "Either this roll or you roll over and die!"
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg')
	var/amt = 3

	w_class = 4.0
	throwforce = 0.0

/obj/item/weapon/bandages/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (icon_state != "bandages")	return
	if (ishuman(M) && ishuman(user))
		var/mob/living/carbon/human/H = M
		var/mob/living/carbon/human/U = user
		var/Z = U.zone_sel.selecting
		if (Z in list("eyes", "mouth"))	Z = "head"
		var/datum/organ/external/E = (H.organs[Z]) ? H.organs[Z] : null
		if(E)
			if(E.bandages)
				U << "[SGRN]That part is already bandaged.[_S]"
				return

			var/exposed = 1
			switch(E.name)
				if("head")
					if(istype(H.head,/obj/item/clothing/head/hood) || istype(H.wear_mask,/obj/item/clothing/mask/noh))	exposed = 0
				if("chest", "l_arm", "r_arm")
					if(H.w_uniform || H.wear_suit)	exposed = 0
				if("groin")
					if(H.uwear || H.trousers)	exposed = 0
				if("l_leg", "r_leg")
					if(istype(H.trousers,/obj/item/clothing/bottom/blacktrousers))	exposed = 0
				if("l_foot")
					if(H.l_shoe || H.l_sock)	exposed = 0
				if("r_foot")
					if(H.r_shoe || H.r_sock)	exposed = 0

			if(!exposed)
				U << "[SGRN]That part is not exposed.[_S]"
				return

			U.visible_message("[SBLU][chaticon(U)] bandages [(H == U) ? "[his(H)] own" : "[chaticon(H)]'s"] [parse_zone(E.name)].[_S]")
			playsound(H.loc, 'sound/jbsounds/bandage.ogg', 60)
			E.bandages += 10
			src.amt--
			if(!src.amt)
				U.drop_from_slot(src)
				del(src)
		return

/datum/organ/external/proc/get_damage()
	return src.brute_dam + src.burn_dam


/datum/organ/external/proc/damage_state_text()

	var/tburn = 0
	var/tbrute = 0

	if(burn_dam ==0)
		tburn =0
	else if (src.burn_dam < (src.max_damage * 0.25 / 2))
		tburn = 1
	else if (src.burn_dam < (src.max_damage * 0.75 / 2))
		tburn = 2
	else
		tburn = 3

	if (src.brute_dam == 0)
		tbrute = 0
	else if (src.brute_dam < (src.max_damage * 0.25 / 2))
		tbrute = 1
	else if (src.brute_dam < (src.max_damage * 0.75 / 2))
		tbrute = 2
	else
		tbrute = 3

	return "[tbrute][tburn]"

// new damage icon system
// adjusted to set damage_state to brute/burn code only (without r_name0 as before)

/datum/organ/external/proc/update_icon()
	var/n_is = src.damage_state_text()
	if (n_is != src.damage_state)
		src.damage_state = n_is
		return 1
	return 0
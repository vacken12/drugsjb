/obj/item/weapon/medical
	name = "medical pack"
	icon = 'icons/obj/items.dmi'
	var/amount = 5
	w_class = 3
	throw_speed = 4
	throw_range = 20
	var/heal_brute = 0
	var/heal_burn = 0

/obj/item/weapon/medical/bruise_pack
	name = "bruise pack"
	desc = "A pack designed to treat blunt-force trauma."
	icon_state = "brutepack"
	heal_brute = 60

/obj/item/weapon/medical/ointment
	name = "ointment"
	icon_state = "ointment"
	heal_burn = 40


/obj/item/weapon/medical/examine()
	if (src.amount <= 0)
		del(src)
		return

	if(..())
		usr << "[SBLU]\icon[src] There [src.amount == 1 ? "is" : "are"] [src.amount] [src.name]\s left on the stack![_S]"
		return 1

/obj/item/weapon/medical/attack_hand(mob/user as mob)
	if (user.r_hand == src || user.l_hand == src)
		var/obj/item/weapon/medical/split = new src.type(user)
		split.amount = 1
		src.amount--

		if (user.hand)
			user.l_hand = split
		else
			user.r_hand = split

		split.layer = 20

		if (src.amount < 1)
			del(src)
			return
	else
		..()

/obj/item/weapon/medical/attackby(obj/item/weapon/medical/W as obj, mob/user as mob)
	if (!istype(W, src.type))
		return

	if (W.amount == 5)
		return

	if (W.amount + src.amount > 5)
		src.amount = (W.amount + src.amount) - 5
		W.amount = 5
	else
		W.amount += src.amount
		del(src)

/obj/item/weapon/medical/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if (M.stat == 2)
		user << "[SRED]\The [M] is dead, you cannot help [(M.gender == MALE) ? "him" : "her"]![_S]"
		return 1

	if (user)
		if (M != user)
			M.visible_message("[SRED][M] has been applied with [src] by [user][_S]")
		else
			var/t_himself = "itself"
			if (user.gender == MALE)
				t_himself = "himself"
			else if (user.gender == FEMALE)
				t_himself = "herself"

			M.visible_message("[SRED][M] applied [src] on [t_himself][_S]")

	if (ishuman(M))
		var/mob/living/carbon/human/H = M
		var/datum/organ/external/affecting = H.organs["chest"]

		if (ishuman(user))
			var/mob/living/carbon/human/user2 = user
			var/t = user2.zone_sel.selecting

			if (t in list("eyes", "mouth"))	t = "head"

			if (H.organs[t])	affecting = H.organs[t]
		else
			if (!istype(affecting, /datum/organ/external) || affecting:burn_dam <= 0)
				affecting = H.organs["head"]
				if (!istype(affecting, /datum/organ/external) || affecting:burn_dam <= 0)
					affecting = H.organs["groin"]

		if (affecting.heal_damage(src.heal_brute, src.heal_burn))	H.UpdateDamageIcon()
		else	H.UpdateDamage()
	else
		M.bruteloss = max(0, M.bruteloss - (src.heal_brute/2))
		M.fireloss = max(0, M.bruteloss - (src.heal_burn/2))

	M.updatehealth()

	src.amount--
	if (src.amount <= 0)	del(src)
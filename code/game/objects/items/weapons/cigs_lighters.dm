/obj/item/proc/ignite(mob/user)
	return

/obj/item/weapon/storage/cigarettes
	name = "Cigarettes"
	desc = "If it's good enough for the teachers, it's good enough for you."
	icon = 'icons/obj/cigarettes.dmi'
	icon_state = "gaster"
	item_state = "cigpacket"
	flags = TABLEPASS
	can_hold = list("/obj/item/clothing/mask/cigarette","/obj/item/weapon/rc/food/snacks/pooky")
	can_hold_only = 1

	w_class = 1

	New()
		..()
		if(icon_state == "pooky")	return
		for(var/i = 1 to 6)	new /obj/item/clothing/mask/cigarette(src)

	show_to()
		..()
		icon_state = "[initial(icon_state)]_opened"

	close()
		..()
		icon_state = initial(icon_state)

	gaster
		name = "GASTER cigarettes"
		desc = "A flavour that's out of this time and space!"

	mildraven
		name = "Mild Raven cigarettes"
		icon_state = "mildraven"
		desc = "The intellectual's choice, or so the advertisements say."
		item_state = "cigpacketM"

	warlboro
		name = "Warlboro cigarettes"
		icon_state = "warlboro"
		desc = "Once for the ladies, now for the yankis."

	heaven
		name = "Heaven Stars cigarettes"
		icon_state = "heaven"
		desc = "Crisp, brilliant taste and an umami that stands out."

	lucky
		name = "Lucky Smile cigarettes"
		icon_state = "lucky"
		desc = "Be happy-go-lucky with Lucky Smiles!"

	cope
		name = "COPE cigarettes"
		icon_state = "cope"
		desc = "You hope they're as good as the package looks."
		item_state = "cigpacketC"

	pooky
		name = "Pooky Sticks"
		icon = 'icons/obj/food.dmi'
		icon_state = "pooky"
		desc = "Sweet sticks to give you sugary kicks."
		New()
			..()
			for(var/i = 1 to 6)	new /obj/item/weapon/rc/food/snacks/pooky(src)

#define ZIPPO_LUM 2

/obj/item/weapon/zippo
	name = "zippo lighter"
	desc = "Makes bad habits look infinitely cooler."
	icon = 'icons/obj/items.dmi'
	icon_state = "zippo"
	var/lit = 0
	flags = ONBELT | TABLEPASS
	dropsound = list('sound/jbsounds/drop_blade.ogg')
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')

	w_class = 1
	throwforce = 4.0

/obj/item/weapon/zippo/proc/update_brightness()
	set_light(lit ? 3 : 0)

/obj/item/weapon/zippo/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(H.flammable > 0 && src.lit)	H.on_fire = 1

		var/obj/item/clothing/mask/cigarette/CIG
		if(istype(H.wear_mask,/obj/item/clothing/mask/cigarette) && !H.wear_mask:lit) CIG = H.wear_mask
		else if(!CIG && istype(H.l_hand,/obj/item/clothing/mask/cigarette) && !H.l_hand:lit) CIG = H.l_hand
		else if(!CIG && istype(H.r_hand,/obj/item/clothing/mask/cigarette) && !H.r_hand:lit) CIG = H.r_hand

		if(CIG && !CIG.lit && src.lit)
			user.visible_message("<I>[chaticon(user)] smoothly lights [chaticon(H)]'s cigarette.</I>")
			CIG.ignite(user)
			return
	..()

/obj/item/weapon/zippo/attack_self(mob/user)
	if(user.r_hand == src || user.l_hand == src)
		src.lit = !src.lit
		src.icon_state = "zippo[src.lit ? "on" : ""]"
		playsound(user.loc, !src.lit ? 'sound/jbsounds/lighter_on.ogg' : 'sound/jbsounds/lighter_off.ogg', 45)
		update_brightness()
	else	return ..()

/obj/item/weapon/zippo/pickup(mob/user)
	spawn()	update_brightness()

/obj/item/weapon/zippo/dropped(mob/user)
	update_brightness()

/obj/item/clothing/mask/cigarette
	name = "cigarette"
	icon_state = "cigoff"
	desc = "If it's good enough for the teachers, it's good enough for you."
	throw_speed = 0.5
	w_class = 1
	slot_flags = SLOT_EARS|SLOT_FACE
	var/lit = 0
	var/smoketime = 300

/obj/item/clothing/mask/cigarette/butt
	name = "cigarette butt"
	desc = "Old habits die hard."
	icon_state = "cigbutt"
	lit = -1

/obj/item/clothing/mask/cigarette/ignite(mob/user)
	if(!src.lit)
		src.lit = 1
		src.icon_state = "cigon"
		playsound(get_turf(src),'sound/jbsounds/lighter_cigarette.ogg', rand(25,50), 1)
		processing_items.Add(src)
		return 1
	return

/obj/item/clothing/mask/cigarette/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(H.flammable > 0 && src.lit)	H.on_fire = 1

		var/obj/item/clothing/mask/cigarette/CIG
		if(istype(H.wear_mask,/obj/item/clothing/mask/cigarette) && !H.wear_mask:lit)			CIG = H.wear_mask
		else if(!CIG && istype(H.l_hand,/obj/item/clothing/mask/cigarette) && !H.l_hand:lit)	CIG = H.l_hand
		else if(!CIG && istype(H.r_hand,/obj/item/clothing/mask/cigarette) && !H.r_hand:lit)	CIG = H.r_hand

		if(CIG && !CIG.lit && src.lit)
			user.visible_message("<I>[chaticon(user)] lights [chaticon(H)]'s cigarette with [his(user)] own.</I>")
			CIG.ignite(user)
			return
	..()

/obj/item/clothing/mask/cigarette/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(!src.lit)
		if( ( istype(W, /obj/item/weapon/zippo) ||  istype(W, src.type) ) && W:lit)
			user.visible_message("<I>[chaticon(user)] smoothly lights [src] with [chaticon(W)].</I>")
			src.ignite(user)

/obj/item/clothing/mask/cigarette/process()
	if(src.lit == 1)
		src.smoketime--
		if(src.smoketime < 1)
			if(ismob(loc))	loc << "<I>[SRED]Your [src.name] goes out.[_S]</I>"
			src.turn_into_butt()
			processing_items.Remove(src)
			return

/obj/item/clothing/mask/cigarette/HasEntered(AM as mob|obj)
	if (ishuman(AM) && src.lit == 1 && isturf(src.loc) && in_range(src, usr))
		var/mob/living/carbon/human/H = AM
		if(H.stat || H.stunned || H.lying)	return
		src.put_out(AM, 1)
	..()

/obj/item/clothing/mask/cigarette/proc/put_out(mob/user as mob, var/step=0)
	if(src && user && src.lit == 1 && isturf(src.loc) && in_range(src, usr))
		user.friendly_approach(src)
		user.visible_message("<I>[chaticon(user)] [step ? "puts out" : "drops and treads on"] the lit [src.name].</I>")
		src.turn_into_butt()
		return

/obj/item/clothing/mask/cigarette/proc/turn_into_butt()
	src.name = "cigarette butt"
	src.desc = "Old habits die hard."
	src.icon_state = "cigbutt"
	src.lit = -1
	return

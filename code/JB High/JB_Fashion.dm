/obj/item/clothing
	name = "clothing"
	icon = 'icons/obj/JB_clothes.dmi'
	dropsound = list('sound/jbsounds/drop_clothes.ogg')
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg',\
	'sound/jbsounds/atk_clothes4.ogg')
	throwforce = 0.0
	var/armor_rating = 0.0
	var/max_dmg_redu = 3.0
	var/list/covered_body_parts = list()

/obj/item/clothing/ears
	slot_flags = SLOT_EARS

/* ********************************** */
/*                Socks               */
/obj/item/weapon/sock
	name = "sock"
	icon = 'icons/obj/JB_clothes.dmi'
	icon_state = "sock"
	desc = "Have the decency to at least keep these on."
	slot_flags = SLOT_SOCK
	dropsound = list('sound/jbsounds/drop_clothes.ogg')
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg')

	w_class = 2.0
	throwforce = 0.0

	black
		icon_state = "blacksock"
		item_state = "blackgloves"

/* ********************************** */
/*                Shoes               */
/obj/item/clothing/shoes
	name = "shoe"
	desc = "You wouldn't want to ruin the leather, but you might need to."
	w_class = 3.0
	slot_flags = SLOT_SHOE
	dropsound = list('sound/jbsounds/drop_shoe.ogg')
	hitsound = list('sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')

/obj/item/clothing/shoes/black
	icon_state = "blackshoe"

/obj/item/clothing/shoes/brown
	icon_state = "brownshoe"

/obj/item/clothing/shoes/church
	name = "holy heels"
	icon_state = "churchheel"
	desc = "Made for walking all over Ghouls."

/obj/item/clothing/shoes/cosplay
	name = "cosplay high heel"
	icon_state = "heel"
	desc = "Made for walking."
	removable = 0

	New()
		..()
		if(ishuman(loc))
			var/mob/M = loc
			if(M.gender == MALE)
				src.name = "cosplay boot"
				src.icon_state = "boot"

obj/item/clothing/shoes/itbe
	name = "tactical boots"
	icon_state = "itbeboot"
	item_state = "blackshoe"
	desc = "You'd hate to be the scumbag with his face under the heel."
	gender = PLURAL

/obj/item/clothing/shoes/blood
	name = "blood"
	icon_state = "blood"
	desc = "You've got blood on your feet."
	removable = 0

	dropped()
		del(src)
		return

	attack_hand(mob/user)
		if(user == loc)	user << "[SMAG]Shit! I need to wash my feet![_S]"
		..()

/* ********************************** */
/*               Gloves               */
/obj/item/clothing/gloves
	name = "glove"
	desc = "Your hand will stay clean unlike your conscious."
	w_class = 2.0
	attack_verb = list("slapped")
	slot_flags = SLOT_HAND

/obj/item/clothing/gloves/black
	icon_state = "blackgloves"
	item_state = "blackgloves"

/obj/item/clothing/gloves/white
	icon_state = "whitegloves"
	item_state = "whitegloves"

/obj/item/clothing/gloves/blood
	name = "blood"
	desc = "You have blood in your hands.."
	icon_state = "blood"
	removable = 0
	var/write = 16

	attack_hand(mob/user)
		if(user == loc)	user << "[SMAG]Shit! I need to wash my hands![_S]"
		..()

	verb/Bloodwriting()
		set src in usr

		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return

		if(ishuman(usr))
			var/mob/living/carbon/human/H = usr
			var/W = 0.0
			var/B_nums = 0.0
			for(var/obj/item/clothing/gloves/blood/B in H)
				W += B.write
				B_nums++

			if(!W)
				H << "[SRED]<B>The blood has dried and can no longer be smeared.</B>[_S]"
				return

			if(!B_nums)
				H << "[SMAG]<B>I have no blood to write with..</B>[_S]"
				return

			var/I = input("You will leave your message in front of you.\nYou can only use [W] letters.\nUse them wisely.",\
			"Message In Blood", null) as text
			I = trim(I)
			if(I)
				var/turf/T = get_step(H.loc, H.dir)

				if(length(I) > W)
					H << "[SRED]<B>The message is too long.</B>[_S]"
					return

				if(istype(T,/turf/unsimulated/floor/pool) || (locate(/obj/wall_divider) in T) || (locate(/obj/decal) in T))
					H << "[SRED]<B>This isn't a suitable surface to write on.</B>[_S]"
					return

				for(var/obj/AM in T)
					if(AM.density || istype(AM,/obj/landmark))
						H << "[SRED]<B>There's something in the way.</B>[_S]"
						return

				if(!do_after(H, length(I)*6))	return

				var/i = 1
				for(var/obj/item/clothing/gloves/blood/B in H)
					if(B_nums == 2)
						if(i == 1)	B.write -= floor(length(I)/2)
						else		B.write -= ceil(length(I)/2)
					else			B.write -= length(I)

				var/obj/O = new/obj/decal/cleanable/bloodfx(T)
				O.name = "message in blood"
				O.desc = I
				O.tag = "[H.ckey]" + "[world.timeofday]"
				O.icon_state = "message"
				O.dir = pick(alldirs)
				O.layer = 3.5
				playsound(O.loc, 'sound/jbsounds/blood_spill.ogg', 40)
				weak_shake(O)
				H.visible_message("[SRED][chaticon(H)] writes a message in blood.[_S]","[SBLU]You write a message in blood.[_S]")
				log_game("[H.ckey] wrote \"[I]\" with blood (X.Y.Z: [H.x].[H.y].[H.z])")
				return

		return

	dropped()
		del(src)
		return
/* ********************************** */
/*                 Eyes               */
/obj/item/clothing/glasses
	name = "glasses"
	w_class = 2.0
	slot_flags = SLOT_EYES
	dropsound = list('sound/jbsounds/drop_glass.ogg')

/obj/item/clothing/glasses/blindfold
	name = "blindfold"
	icon_state = "blindfold"
	desc = "Probably left behind by an insomniac, you hope."
	dropsound = list('sound/jbsounds/drop_clothes.ogg')

/obj/item/clothing/glasses/blindfold/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M

		if(H.glasses)
			user << "[SRED][chaticon(H)] already has something over [his(H)] face.[_S]"
			return

		user.visible_message("[SRED][chaticon(user)] tries putting [chaticon(src)] over [chaticon(H)]'s eyes![_S]")
		if(!do_mob(user, H))	return
		if(!H.glasses)
			if(src.dropsound.len)	playsound(user.loc, pick(src.dropsound), 20)
			user.drop_from_slot(src)
			src.loc = H
			src.layer = 20
			H.glasses = src
		return
	..()

/obj/item/clothing/glasses/eyepatch
	name = "eyepatch"
	icon_state = "eyepatch"
	item_state = "blindfold"
	desc = "A permanent reminder of why you don't run with sharp objects anymore."
	dropsound = list('sound/jbsounds/drop_clothes.ogg')

/obj/item/clothing/glasses/sun
	name = "sunglasses"
	icon_state = "sun"
	item_state = "sunglasses"
	desc = "Hides red eyes, black eyes, purple eyes, missing eyes, bleeding eyes..."

	badass
		name = "badass triangles"
		icon_state = "badass"
		desc = "Maybe a boomerang? No way you're testing that out."

/obj/item/clothing/glasses/thermal
	name = "thermographic scouter"
	icon_state = "thermal"
	item_state = "glasses"
	desc = "Discover the hottest bits you always looked for."

/obj/item/clothing/glasses/nerd
	icon_state = "nerd"
	item_state = "glasses"

/obj/item/clothing/glasses/spiral
	icon_state = "spiral"
	item_state = "glasses"

/* ********************************** */
/*                 Mask               */
/obj/item/clothing/mask
	slot_flags = SLOT_FACE

/obj/item/clothing/mask/noh
	name = "mask"
	desc = "With this, no one can know you're a Student of JB High."
	icon_state = "kitsune"
	item_state = "noh"
	w_class = 3.0

	New()
		..()
		icon_state = pick("kitsune","kitsune","hannya","doji","tengu","rayray")

/obj/item/clothing/mask/blood
	name = "blood"
	icon_state = "blood"
	desc = "You've got blood on your lips."
	removable = 0

	dropped()
		del(src)
		return

	attack_hand(mob/user)
		if(user == loc)	user << "[SMAG]Shit! I need to wash my mouth![_S]"
		..()

/* ********************************** */
/*              Headwear              */
/obj/item/clothing/head
	slot_flags = SLOT_HEAD

/obj/item/clothing/head/ribbon
	name = "girl's ribbon"
	icon_state = "ribbon"
	item_state = "sock"
	desc = "Ribbons make the ugliest of girls look cute!"

/obj/item/clothing/head/vampribbon
	name = "girl's ribbon"
	icon_state = "vamp_ribbon"
	desc = "So cute, and yet, so lethal."

	covered_body_parts = list("head")
	armor_rating = 2.0
	max_dmg_redu = 3.0

/obj/item/clothing/head/cosplay
	name = "rabbit ears"
	icon_state = "cosplayears"
	desc = "Sits just on the border of your waking mind."
	gender = PLURAL
	removable = 0

	covered_body_parts = list("head")
	armor_rating = 5.0
	max_dmg_redu = 5.0

/obj/item/clothing/head/headband
	name = "hachimaki"
	icon_state = "headband"
	item_state = "whitegloves"
	desc = "Fills you with suicidal patriotism."

/obj/item/clothing/head/nurse
	name = "nurse's cap"
	icon_state = "nursehat"
	item_state = "whitegloves"
	desc = "Just looking at it makes you want to get hurt on purpose..."

/obj/item/clothing/head/maid
	name = "maid's headdress"
	icon_state = "maidheaddress"
	item_state = "whitegloves"
	desc = "It's unclear if this serves a practical purpose outside of looking kawaii."

/obj/item/clothing/head/cap
	name = "boy's cap"
	icon_state = "cap"
	item_state = "blackskirt"
	desc = "This hasn't been part of the uniform for quite some time."
	var/initial_icon = "cap"

	verb/Flip_Cap()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return

		icon_state = (icon_state == initial_icon) ? "[initial_icon]2" : initial_icon
		usr.visible_message("[SGRN][chaticon(usr)] flips [his(usr)] [chaticon(src)].[_S]","[SGRN]You flip [chaticon(src)].[_S]")

	scouncil
		name = "student council member's cap"
		icon_state = "Scap"
		initial_icon = "Scap"
		item_state = null
		desc = "A respectable cap for the Student Council's equally respectable members."

		prez
			name = "student council president's cap"
			icon_state = "SPcap"
			initial_icon = "SPcap"
			desc = "Sits like a crown atop the feared Prez's hot head."

/obj/item/clothing/head/beret
	name = "ITBE beret"
	icon_state = "beret"
	item_state = "chocolate"
	desc = "Dealing with ....... ........ ......... ........... since 18XX."

	covered_body_parts = list("head")
	armor_rating = 2.0
	max_dmg_redu = 3.0

/obj/item/clothing/head/towel
	name = "towel"
	icon_state = "towel"
	desc = "A powerful weapon in a boy's hand; a tragedy on a lady's chest."
	slot_flags = SLOT_HEAD | SLOT_OCLOTHING

/obj/item/clothing/head/towel/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(user.zone_sel.selecting == "groin")
		user.visible_message("[SRED][chaticon(user)] spanks [chaticon(M)]'s butt with [src]![_S]")
		playsound(user.loc, 'sound/jbsounds/H/spank1.ogg', 75)
	else ..()
	return

/obj/item/clothing/head/towel/attack_self(mob/user)
	if(!isturf(user.loc) || istype(user.loc,/turf/unsimulated/floor/pool))	return 0

	for(var/obj/O in user.loc)
		if(!istype(O,/obj/item) && !istype(O,/obj/light) && !istype(O,/obj/stool/ceilingfan) && !istype(O,/obj/wall_divider) && \
		!istype(O,/obj/wall_transparent) && !istype(O,/obj/window) && !istype(O,/obj/chalkboard) && !istype(O,/obj/decal/basketballcourt))
			user << "[SRED]This space is too cluttered.[_S]"
			return

	user.visible_message("[chaticon(user)] spreads [chaticon(src)] out on the floor.")
	new/obj/stool/bed/towel(user.loc)
	user.drop_from_slot(src)
	playsound(user.loc, 'sound/jbsounds/drop_clothes.ogg', 20)
	del(src)
	return

/obj/stool/bed/towel
	name = "towel"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "toweldown"
	desc = "You wish you were at the beach, but this helps give the illusion."

/obj/stool/bed/towel/MouseDrop(over_object, src_location, over_location)
	..()
	if (over_object == usr && !src.buckled && (in_range(src, usr) && ishuman(usr) && !usr.stat && usr.client && !usr.lying))
		usr.visible_message("[SBLU][chaticon(usr)] folds up [src].[_S]")
		new/obj/item/clothing/head/towel(get_turf(src))
		playsound(usr.loc, 'sound/jbsounds/drop_clothes.ogg', 20)
		del(src)
	return

/obj/item/clothing/head/partyhat
	name = "party hat"
	icon_state = "bluepartyhat"
	desc = "Party!!!"

/obj/item/clothing/head/hood
	name = "mysterious hood"
	icon_state = "hood"
	desc = "Shroud yourself to all but the Blue."

/mob/proc/hiding_identity()
	if(istype(src.wear_mask,/obj/item/clothing/mask/noh))	return 1
	if(istype(src.wear_mask,/obj/item/weapon/underwear))	return 1
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(istype(H.head,/obj/item/clothing/head/hood))	return 1
	return 0

/* ********************************** */
/*              Underwear             */
/obj/item/weapon/underwear
	name = "underwear"
	icon = 'icons/obj/JB_clothes.dmi'
	icon_state = "white_undies"
	item_state = "sock"
	desc = "Despite being so taut, they can stretch all the way up and over a head!"
	dropsound = list('sound/jbsounds/mood_shy.ogg')
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg')
	flags = FPRINT | TABLEPASS | UNDERWEAR
	slot_flags = SLOT_UNDY | SLOT_FACE
	var/bra = 1.0

	w_class = 2.0
	throwforce = 0.0

	New()
		..()
		if(istype(src,/obj/item/weapon/underwear/pantsu) || prob(60))	return
		color = "#[pick("3366FF","292929","8282AE","FF00FF","009900","990000","000099","FFFF00","FF33CC")]"

/obj/item/weapon/underwear/pantsu
	name = "pantsu"
	icon_state = "pantsu"
	desc = "Highly coveted, yet you could buy them from a vending machine not far from here."
	slot_flags = SLOT_UNDY | SLOT_HEAD | SLOT_FACE

	New()
		..()
		if(icon_state != "pantsu" || prob(50))	return
		color = "#[pick("CD9AE0","3384F0","8282AE","EA30A0","E06117","1C1C1C","4D4D4D","993366","99FF66","FFCC00")]"

	verb/Adjust_Bra()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return

		if(usr.gender == MALE)
			usr << "[SMAG]What the fuck am I doing?![_S]"
			return

		bra = !bra
		if(bra)	usr << "[SGRN]You put your bra on.[_S]"
		else	usr << "[SGRN]You take your bra off.[_S]"

/obj/item/weapon/underwear/pantsu/striped
	icon_state = "stripedpantsu"
	desc = "Like palm reading, you can find out a lot about the owner from the pattern."
	New()
		..()
		if(prob(50))	icon_state += "2"


/obj/item/weapon/underwear/pantsu/cow
	icon_state = "cowpantsu"
	desc = "Might as well celebrate The Year of the Ox!"

/obj/item/weapon/underwear/pantsu/kuro
	icon_state = "kuropantsu"
	desc = "Creepy, but kinda cute."

/* ********************************** */
/*                Wallet              */
/obj/item/weapon/storage/pocket
	name = "pocket"
	desc = "For putting things into."

	right/name = "right pocket"
	left/name  = "left pocket"

/obj/item/weapon/storage/wallet
	name = "wallet"
	desc = "Your ID is in here. Your identity is here, too."
	icon_state = "wallet"
	w_class = 1.0
	can_hold = list("/obj/item/weapon/card","/obj/item/weapon/paper","/obj/item/weapon/pen","/obj/item/weapon/zippo",\
"/obj/item/weapon/sheet/yen","/obj/item/weapon/switchblade","/obj/item/weapon/memory_extractor")
	can_hold_only = 1

/obj/item/weapon/storage/wallet/MouseDrop(obj/over_object as obj)
	if (ishuman(usr))
		var/mob/living/carbon/human/M = usr
		if (!istype(over_object, /obj/screen))	return ..()
		if (!M.restrained() && !M.stat && src.loc == M)
			if (over_object.name == "Holding (Right)" && !M.r_hand)
				M.u_equip(src)
				M.r_hand = src
			else if (over_object.name == "Holding (Left)" && !M.l_hand)
				M.u_equip(src)
				M.l_hand = src
			else return
			playsound(src.loc, "rustle", 50, 0, -5)
			M.update_clothing()
			return
		if(over_object == usr && in_range(src, usr) || usr.contents.Find(src))
			if (usr.s_active)	usr.s_active.close(usr)
			src.show_to(usr)
			return
	return

/obj/item/weapon/sheet/yen
	name = "Yen"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "yen"
	desc = "One day you vow to have more, but right now you're Only A Lad."
	w_class = 1.0
	dropsound = list('sound/jbsounds/vend_coins.ogg')
	hitsound = list('sound/jbsounds/atk_tap.ogg')

/obj/item/weapon/sheet/yen/examine()
	if(..())
		usr << "<I>This holds ¥[amount].</I>"
		return 1

/obj/item/weapon/sheet/yen/attack_hand(mob/user as mob)
	if ((user.r_hand == src || user.l_hand == src))
		var/new_amount = input("How much to take?","Yen") as num
		new_amount = floor(new_amount)
		if(new_amount > amount) new_amount = amount
		if(new_amount <= 0)	return
		var/obj/item/weapon/sheet/yen/F = new /obj/item/weapon/sheet/yen( user )
		F.amount	= new_amount
		src.amount -= new_amount
		F.attack_hand(user)
		user << "[SGRN]You take ¥[F.amount].[_S]"
		if (src.amount < 1)
			del(src)
			return
	else	..()
	return

/obj/item/weapon/sheet/yen/attackby(obj/item/weapon/sheet/yen/W as obj, mob/user as mob)
	if (istype(W, /obj/item/weapon/sheet/yen))
		W.amount += src.amount
		user << "[SGRN]You now hold ¥[W.amount].[_S]"
		del(src)
		return
	else ..()

/obj/item/weapon/sheet/yen/attack_self(mob/user)
	if(usr.last_special <= world.time)
		user.last_special = world.time + 20
		user.visible_message("[chaticon(user)] flips a Yen coin. <I><B>It lands on [rand(0,1) ? "heads" : "tails"].</B></I>")
		playsound(user.loc, 'sound/jbsounds/coin_flip.ogg', 65)
	return

/* ********************************** */
/*                 Neck               */
/obj/item/clothing/neck
	desc = "Destined to be around a neck."
	flags = FPRINT | TABLEPASS
	slot_flags = SLOT_NECK

/obj/item/clothing/neck/tie
	name = "tie"
	icon_state = "redtie"
	slot_flags = SLOT_NECK | SLOT_HEAD

/obj/item/clothing/neck/church
	name = "holy cross"
	icon_state = "holycross"

/obj/item/clothing/neck/holster
	name = "gun holster"
	icon_state = "holster0"
	desc = "Wear under your neck tightly concealed under kevlar."
	var/obj/item/weapon/gun/itbegun/gun

/obj/item/clothing/neck/holster/attackby(obj/item/I as obj, mob/user as mob)
	if(istype(I,/obj/item/weapon/gun/itbegun) && !src.gun)
		user.drop_from_slot(I)
		src.gun = I
		I.loc = src
		user.visible_message("[chaticon(user)] puts [chaticon(I)] in [chaticon(src)].")
		src.icon_state = "holster[!isnull(src.gun)]"
	else ..()

/obj/item/clothing/neck/holster/attack_hand(mob/user as mob)
	if(src.gun && src.loc == user)
		var/obj/item/I = src.gun
		I.loc = get_turf(user)
		I.attack_hand(user)
		user.visible_message("[SBLU][chaticon(user)] takes [chaticon(I)] out from[chaticon(src)].[_S]")
		src.gun = null
		src.icon_state = "holster[!isnull(src.gun)]"
	else ..()

/* ********************************** */
/*               Jacket               */
/obj/item/clothing/suit
	name = "suit"
	var/tuck = 0.0
	flags = FPRINT | TABLEPASS
	slot_flags = SLOT_OCLOTHING

obj/item/clothing/suit/blazer
	name = "blazer"
	icon_state = "blazer"
	item_state = "blazer"
	desc = "Fits around young bodies so well, you can't imagine school without it."
	slot_flags = SLOT_OCLOTHING | SLOT_BELT
	var/initial_icon = "blazer"

	verb/Button_Jacket()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return

		icon_state = (icon_state == initial_icon) ? "[initial_icon]U" : initial_icon
		usr.visible_message("[SGRN][chaticon(usr)] [icon_state == initial_icon ? "" : "un"]buttons [his(usr)] [chaticon(src,1)].[_S]",\
		"[SGRN]You [icon_state == initial_icon ? "" : "un"]button [chaticon(src)].[_S]")

obj/item/clothing/suit/sblazer
	name = "student council blazer"
	icon_state = "Sblazer"
	item_state = "blazer"
	desc = "A respectable blazer with a respectable armband."

	prez
		name = "student council president blazer"
		icon_state = "SPblazer"

obj/item/clothing/suit/sgakuran
	name = "student council gakuran"
	icon_state = "Sgakuran"
	item_state = "blackturtleneck"
	desc = "A respectable navy blue gakuran reminiscent of better times."

	prez
		name = "student council president gakuran"
		icon_state = "SPgakuran"
		item_state = "whiteshirt"
		desc = "Stiff and straight, just like the wearer."

obj/item/clothing/suit/blazer/gakuran
	name = "gakuran"
	icon_state = "gakuran"
	item_state = "blackturtleneck"
	desc = "This uniform exudes discipline, but be careful not to look like a dokyun."
	initial_icon = "gakuran"
	flags =  FPRINT | TABLEPASS | ONBACK
	slot_flags = SLOT_OCLOTHING | SLOT_BELT

obj/item/clothing/suit/summer
	name = "shortsleeve shirt"
	icon_state = "summertop"
	item_state = "whiteshirt"
	desc = "Fits around young bodies so well, you can't imagine school without it."
	slot_flags = SLOT_OCLOTHING
	tuck = 1.0

	verb/Button_Shirt()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return
		icon_state = (icon_state == "summertop") ? "summertopU" : "summertop"
		usr.visible_message("[SGRN][chaticon(usr)] [icon_state == "summertop" ? "" : "un"]buttons [his(usr)] [chaticon(src,1)].[_S]",\
		"[SGRN]You [icon_state == "summertop" ? "" : "un"]button [chaticon(src)].[_S]")

	verb/Tuck_Buttonup()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned || !ishuman(usr))	return
		src.tuck = !src.tuck
		usr << "[SGRN]You [src.tuck ? "" : "un"]tuck[src.tuck ? " in" : ""] [chaticon(src)].[_S]"

obj/item/clothing/suit/fuku
	name = "sailor fuku"
	icon_state = "fuku"
	item_state = "whiteshirt"
	desc = "Fits around young bodies so well, you can't imagine school without it."

obj/item/clothing/suit/fuku/long
	name = "dark sailor fuku"
	icon_state = "longfuku"
	item_state = "blackturtleneck"

obj/item/clothing/suit/sweatervest
	name = "sweater vest"
	icon_state = "sweatervest"
	item_state = "gymshirt"
	desc = "Fits around young bodies so well, you can't imagine school without it."
/*
	New()
		..()
		color = sweater_color
var/sweater_color
*/
obj/item/clothing/suit/robe
	name = "mysterious robes"
	icon_state = "disguise"
	desc = "Conceal your identity, but the Eye will never forget."

obj/item/clothing/suit/cosplay
	name = "cosplay outfit"
	icon_state = "cosplay"
	desc = "No one can take you seriously in this dorky thing..."
	removable = 0

	covered_body_parts = list("chest","groin","l_arm","r_arm","l_leg","r_arm","l_hand","r_hand","l_foot","r_foot")
	armor_rating = 5.0
	max_dmg_redu = 6.0

	New()
		..()
		if(ishuman(loc))
			var/mob/M = loc
			if(M.gender == MALE)	src.icon_state = "gi"

obj/item/clothing/suit/apron
	name = "cooking apron"
	icon_state = "apron"
	item_state = "bandages"
	desc = "Protects your undershirt from undesirable fluids."

obj/item/clothing/suit/blazer/redjacket
	name = "red leather jacket"
	icon_state = "redjacketU"
	item_state = "redleatherjacket"
	desc = "Dress code rules say that such jackets are bad for education."
	initial_icon = "redjacket"

obj/item/clothing/suit/nurse
	name = "nurse's dress"
	icon_state = "nurse"
	item_state = "whiteshirt"
	desc = "She's not here today, it seems."

obj/item/clothing/suit/maid
	name = "maid's dress"
	icon_state = "maid"
	item_state = "blackturtleneck"
	desc = "This is used by JB-Kouchou's assistants... Better not touch it."

/obj/item/clothing/suit/church
	name = "holy garb"
	desc = "These will protect you from much more than just the Wicked."
	icon_state = "churchsuitM"

	covered_body_parts = list("chest","groin","l_arm","r_arm","l_leg","r_arm")
	armor_rating = 1.5
	max_dmg_redu = 3.0

/obj/item/clothing/suit/vamp
	name = "dead apostle armour"
	icon_state = "vampirecape"
	desc = "Supernaturally designed to crush Silver to bits."

	covered_body_parts = list("chest","groin","l_arm","r_arm","l_leg","r_arm")
	armor_rating = 2.0
	max_dmg_redu = 3.0

/obj/item/clothing/suit/itbe
	name = "kevlar vest"
	icon_state = "armor"
	item_state = "blackturtleneck"
	desc = "Won't do much for all those other body parts."

	covered_body_parts = list("chest","groin")
	armor_rating = 2.0
	max_dmg_redu = 5.0

/* ********************************** */
/*                Shirt               */

/obj/item/clothing/under
	flags = FPRINT | TABLEPASS
	slot_flags = SLOT_UNIFORM

	verb/Tuck_Shirt()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned || !ishuman(usr))	return
		var/mob/living/carbon/human/H = usr
		if(H.wear_suit && H.wear_suit.tuck)	return
		H.tucked = !H.tucked
		usr << "[SGRN]You [H.tucked ? "" : "un"]tuck[H.tucked ? " in" : ""] [chaticon(src)].[_S]"

obj/item/clothing/under/whiteshirt
	name = "shirt"
	icon_state = "whiteshirt"
	item_state = "whiteshirt"
	desc = "An endearing and humble garment that you will remember fondly if you live long enough."

	verb/Roll_Sleeves()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return

		if(ishuman(usr))
			var/mob/living/carbon/human/H = usr
			if(H.wear_suit)
				H << "[SMAG]I better take off my [chaticon(H.wear_suit,1)] first.[_S]"
				return

		icon_state = (icon_state == "whiteshirt") ? "whiteshirtR" : "whiteshirt"

		usr.visible_message("[SGRN][chaticon(usr)] rolls [icon_state == "whiteshirt" ? "down" : "up"] [his(usr)] sleeves.[_S]",\
		"[SGRN]You roll [icon_state == "whiteshirt" ? "down" : "up"] the sleeves on [chaticon(src)].[_S]")

obj/item/clothing/under/tshirt
	name = "t-shirt"
	icon_state = "basictee"
	desc = "Boring, cheap and unremarkable; it's the perfect fit for you."
	New()
		..()
		color = pick("#[pick("333333","990000","FF0066","FFFF66","33CC33","9966FF","333399","0066CC","CC0000","663300","FF9900","EAEAEA")]")

obj/item/clothing/under/blackturtleneck
	name = "turtleneck"
	icon_state = "blackturtleneck"
	desc = "Provided neck protection is negligible."

obj/item/clothing/under/springtop
	name = "shirt"
	icon_state = "springtop"
	item_state = "whiteshirt"
	desc = "An endearing and humble garment that you will remember fondly if you live long enough."

	verb/Button_Shirt()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return
		var/mob/living/carbon/human/H
		if(ishuman(usr))
			H = usr
			if(H.wear_suit)
				H << "[SMAG]I better take off my [chaticon(H.wear_suit,1)] first.[_S]"
				return
		icon_state = (icon_state == "springtop") ? "springtopU" : "springtop"
		usr.visible_message("[SGRN][chaticon(usr)] [icon_state == "springtop" ? "" : "un"]buttons [his(usr)] [chaticon(src,1)].[_S]",\
		"[SGRN]You [icon_state == "springtop" ? "" : "un"]button [chaticon(src)].[_S]")
		if(H && icon_state == "springtopU")	H.tucked = 0

obj/item/clothing/under/gymshirt
	name = "gym uniform"
	icon_state = "gymshirt"
	desc = "Stark white makes anything more noticeable."

obj/item/clothing/under/swimsuit
	name = "swimsuit"
	icon_state = "swimsuit"
	desc = "These used to be white. The old colour was quickly deemed unfit for swimming lessons."

obj/item/clothing/under/dqntanktop
	name = "black tanktop"
	icon_state = "dqntanktop"
	item_state = "blackturtleneck"
	desc = "Cut-off sleeves with a symbol of peace make quite the fashion statement."

/obj/item/clothing/under/church
	name = "holy wear"
	icon_state = "churchM"
	item_state = "blackturtleneck"
	desc = "God would never send you into a battle without style."

/obj/item/clothing/under/vampire
	name = "dead apostle garb"
	icon_state = "vampire"
	desc = "Supernaturally designed to crush Silver to bits."

/obj/item/clothing/under/leotard
	name = "ITBE leotard"
	icon_state = "leotard"
	item_state = "blackturtleneck"
	desc = "Clearly, the ITBE had your body's full mobility in mind."

/* ********************************** */
/*                Pants               */
obj/item/clothing/bottom
	var/obj/item/weapon/storage/pocket/l_pock = null
	var/obj/item/weapon/storage/pocket/r_pock = null
	flags = FPRINT | TABLEPASS
	slot_flags = SLOT_TROUSERS

	New()
		..()
		l_pock = new/obj/item/weapon/storage/pocket/left(src)
		r_pock = new/obj/item/weapon/storage/pocket/right(src)

obj/item/clothing/bottom/blacktrousers
	name = "slacks"
	icon_state = "blacktrousers"
	desc = "Ordinary pants, it's the lack of them that makes you extraordinary."
	gender = PLURAL

obj/item/clothing/bottom/strousers
	name = "student council slacks"
	icon_state = "Strousers"
	desc = "Bottomwear of model students."
	gender = PLURAL

	prez
		name = "student council president slacks"
		icon_state = "SPtrousers"

obj/item/clothing/bottom/jeans
	name = "jeans"
	icon_state = "jeans"
	item_state = "Strousers"
	desc = "Nothing more counterculture than aping western fashion trends."
	gender = PLURAL

obj/item/clothing/bottom/khakis
	name = "khakis"
	icon_state = "khakis"
	desc = "Adored by armies and paramilitary organizations alike for being oh so comfortable."
	gender = PLURAL

obj/item/clothing/bottom/dqnskirt
	name = "long skirt"
	icon_state = "dqnskirt"
	item_state = "blackskirt"
	desc = "Supposedly indicates an economic recession."

obj/item/clothing/bottom/swimbriefs
	name = "swim briefs"
	icon_state = "speedo"
	desc = "You're definitely not manly enough to make this look even the least bit flattering."
	gender = PLURAL

obj/item/clothing/bottom/skirt
	name = "skirt"
	icon_state = "blackskirt"
	item_state = "blackskirt"
	desc = "Easy to put on and easy to get off."
	var/initial_icon = "blackskirt"

	verb/Roll_Skirt()
		set src in usr
		if(!usr.client || usr.stat || usr.lying || usr.stunned)	return
		icon_state = (icon_state == initial_icon) ? "[initial_icon]R" : initial_icon
		usr.visible_message("[SGRN][chaticon(usr)] rolls [icon_state == initial_icon ? "down" : "up"] [his(usr)] [chaticon(src,1)].[_S]",\
		"[SGRN]You roll [icon_state == initial_icon ? "down" : "up"] [chaticon(src)].[_S]")

	fuku
		icon_state = "fukuskirt"
		item_state = "fukuskirt"
		initial_icon = "fukuskirt"

	long
		icon_state = "longskirt"
		initial_icon = "longskirt"

obj/item/clothing/bottom/gymshorts
	name = "gym uniform"
	icon_state = "gymshorts"
	desc = "Comfy and easy to wear."

/obj/item/clothing/bottom/vampire
	name = "revealing dress"
	icon_state = "F_vampire"
	desc = "Supernaturally designed to crush Silver to bits."
/* ********************************** */
/*                Belts               */
/obj/item/weapon/brownbelt
	name = "belt"
	desc = "The buckle reads : \"LEVEL 18 CO.\""
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "brownbelt"
	flags = FPRINT | TABLEPASS | ONBELT
	attack_verb = list("whipped", "lashed", "disciplined")
	hitsound = list('sound/jbsounds/H/spank1.ogg')
	dropsound = list('sound/jbsounds/drop_clothes.ogg')
	slot_flags = SLOT_BELT | SLOT_NECK

/*Misc*/

/obj/item/weapon/storage/briefcase/disguise
	name = "mysterious briefcase"
	desc = "Holds mysteries."
	can_hold = list("/obj/item/clothing/suit/robe","/obj/item/clothing/head/hood","/obj/item/clothing/gloves/black","/obj/item/clothing")
	New()
		..()
		new/obj/item/clothing/gloves/black(src)
		new/obj/item/clothing/gloves/black(src)
		new/obj/item/clothing/head/hood(src)
		new/obj/item/clothing/suit/robe(src)
/*PENCIL*/
/obj/item/weapon/pen/pencil
	name = "pencil"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pencil"
	desc = "Most commonly applied to standard white lined paper. Most effectively applied to the whites of your victims eyes."
	item_state = "pencil"
	ink_color = "#3F3F3F"

/obj/item/weapon/pen/pencil/attack_self(mob/user as mob)
	if(icon_state == "pencil")	icon_state = "pencil_erase"
	else						icon_state = "pencil"
	user << "[SBLU]You will now [icon_state == "pencil" ? "write" : "erase"] with [src].[_S]"
	return

/*RULER*/
/obj/item/weapon/scissors
	name = "scissors"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "scissor"
	desc = "Indispensable track equipment."
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	hitsound = list('sound/jbsounds/atk_pen.ogg')

	attack_type = "CUT"
	w_class = 2.0
	force = 2.0
	throwforce = 4.0

/*RULER*/
/obj/item/weapon/ruler
	name = "ruler"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "ruler"
	desc = "Like any ruler, also excels at discipline dispatching."
	dropsound = list('sound/jbsounds/table_set.ogg')
	hitsound = list('sound/jbsounds/atk_ruler1.ogg','sound/jbsounds/atk_ruler2.ogg','sound/jbsounds/atk_ruler3.ogg')

	w_class = 3.0
	force = 3.0
	throwforce = 4.0

/obj/item/weapon/ruler/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M) && user.zone_sel.selecting == "groin")
		var/mob/living/carbon/human/H = M
		if(!M.is_covered("groin") && user.a_intent != "disarm" && H.d_size)
			var/message = ""
			if(user == H)		message = "[SMAG]I'm a grower, not a shower, alright![_S]"
			else
				if(user.gender == MALE)
					switch(H.d_size)
						if(-INFINITY to 5)	message = "You find yourself at a loss for words. Is this even possible? Is it a medical condition?"
						if(5 to 10)			message = "Don't laugh. Don't laugh. Don't laugh. There you go, damnit."
						if(10 to 12)		message = "You feel like yours is bigger. Yeah, that seems about right."
						if(12 to 14)		message = "It seems perfectly average."
						if(14 to 16)		message = "An impressive size, indubitably. Bigger than the average, you surmise."
						if(16 to 20)		message = "Talk about a show-off! Who's [he(H)] trying to impress with this monster?"
						if(20 to INFINITY)	message = "W-WHAT THE HELL?! THIS IS RIDICULOUS! [uppertext(he(H))] COULD BREAK THE EQUIPMENT!"
				else
					switch(H.d_size)
						if(-INFINITY to 5)	message = "HUH? This is just pitiful! Pathetic!"
						if(5 to 10)			message = "Are they supposed to be this small? You feel lied to..."
						if(10 to 12)		message = "You suppose [he(H)] can still be your friend."
						if(12 to 14)		message = "Despite the size, you can safely say there's potential."
						if(14 to 16)		message = "It seems perfectly average."
						if(16 to 20)		message = "Gulp! That seems really big..."
						if(20 to INFINITY)	message = "Oh. My."

			user.visible_message("[SRED][chaticon(user)] measures [chaticon(M)]'s size with [src]![_S]",\
			"\icon[src] <B>The ruler doesn't lie:</B> [H.d_size]cm.</B><BR><I>[message]</I>")
			return
		user.visible_message("[SRED][chaticon(user)] spanks [chaticon(M)]'s butt with [src]![_S]")
		playsound(user.loc, 'sound/jbsounds/H/spank1.ogg', 75)

	else if(user.zone_sel.selecting == "chest" && M.gender == FEMALE && ishuman(M))
		var/mob/living/carbon/human/H = M
		var/message = ""
		if(user == H)		message = "[SMAG]These are my breasts, my oppai. There are many like them, but this pair's mine![_S]"
		else
			if(user.gender == FEMALE)
				switch(H.b_size)
					if("A") message = "With this pair of mosquito bites, you can at least be sure she isn't competition."
					if("B") message = "You could tell they weren't very big, even without the ruler."
					if("C") message = "Is this seriously what's considered average these days??"
					if("D") message = "A cold reaction should mask any signs of envy on your face."
					if("E") message = "This feels sad almost. Not just for you, but for her."
			else
				switch(H.b_size)
					if("A") message = "The purin cup you ate for lunch was probably bigger."
					if("B") message = "Nothing impressive about a perfectly average pair of tits, just don't tell her that."
					if("C") message = "A perfect chest, a breast-sommelier like yourself should sample them!"
					if("D") message = "Anything bigger than a handful, you're risking a sprained tongue -- Tread carefully."
					if("E") message = "These must be onion boobs, they make you want to cry!"
		user.visible_message("[SRED][chaticon(user)] measures [chaticon(M)]'s cup size with [src]![_S]",\
		"<B>They're roughly [H.b_size]-cups.</B><BR><I>[message]</I>")
	else ..()
	return

/*PLIERS*/
/obj/item/weapon/pliers
	name = "pliers"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pliers"
	desc = "Get anything out of something or someone."
	hitsound = list('sound/jbsounds/axe1.ogg','sound/jbsounds/axe2.ogg','sound/jbsounds/axe3.ogg')
	dropsound = list('sound/jbsounds/drop_blade.ogg')

	attack_type = "CUT"
	w_class = 2.0
	force = 5.0
	throwforce = 6.0

/*IT'S TAPE.*/
/obj/item/weapon/handcuffs/tape
	name = "tape"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "tape"
	desc = "This stuff is just so sticky and smells like the Janitor."
	difficulty = 15
	slot_flags = SLOT_FACE | SLOT_EYES

/obj/item/weapon/handcuffs/tape/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!H.wear_mask && user.zone_sel.selecting == "mouth")
			user.visible_message("[SRED][chaticon(user)] tries taping [chaticon(H)]'s mouth![_S]")
			if(!do_mob(user, H))	return
			if(!H.wear_mask)
				user.drop_from_slot(src)
				src.loc = H
				src.layer = 20
				H.wear_mask = src
			return
		else if(!H.glasses && user.zone_sel.selecting == "eyes")
			user.visible_message("[SRED][chaticon(user)] tries taping [chaticon(H)]'s eyes![_S]")
			if(!do_mob(user, H))	return
			if(!H.glasses)
				user.drop_from_slot(src)
				src.loc = H
				src.layer = 20
				H.glasses = src
			return
	..()

/obj/item/weapon/handcuffs/tape/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/shard))	return I.attackby(src, user)
	..()

/obj/decal/tape_door
	anchored = 1.0
	density = 0.0
	opacity = 0.0
	layer = 3.1
	name = "tape"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "tape_door"
	desc = "It's tape."

/obj/decal/tape_door/attack_hand(mob/user as mob)
	user << "[SRED]You rip [src] out the door, breaking it.[_S]"
	del(src)
	return


/*KATANA*/
/obj/item/weapon/twohanded/katana
	name = "katana"
	desc = "This superior weapon can cut clean through steel because it is folded over a thousand times, \
	and is vastly superior to any other weapon on Earth."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "katana"
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	attack_type = "BLADE"
	force = 14.0
	force_unwielded = 14.0
	force_wielded   = 16.0
	throwforce = 14.0
	throw_speed = 5
	throw_range = 7

/obj/item/weapon/twohanded/katana/attack_self(mob/user as mob)
	if(blood_DNA && icon != initial(src.icon))
		user.visible_message("[SRED]<B><I>[chaticon(user)] shakes the blood off [chaticon(src)].</I></B>[_S]")
		src.clean_blood()
		if(istype(user.loc,/turf))	new/obj/decal/cleanable/blood(user.loc)
	..()

/obj/item/weapon/twohanded/katana/throw_impact(atom/hit_atom)
	if(istype(hit_atom, /mob/living))
		var/mob/living/L = hit_atom
		L.stunned += rand(8,14)
		L.visible_message("[SRED][L] is momentarily stunned![_S]")
	..()

/*CLEAVER*/
/obj/item/weapon/cleaver
	name = "meat cleaver"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "cleaver"
	desc = "Most ideal for a butcher-in-practice."
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	attack_type = "CUT"
	force = 9.0
	throwforce = 8.0

/*CHAINSAW*/
/obj/item/weapon/twohanded/chainsaw
	name = "chainsaw"
	desc = "The most rugged lines divide the cleanest."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "chainsaw0"
	attack_type = "CUT"
	hitsound = list('sound/jbsounds/chainsaw_inactive.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	force = 0.0
	force_unwielded = 0.0
	force_wielded   = 16.0

/obj/item/weapon/twohanded/chainsaw/wield(n as num, mob/user as mob)
	..()
	hitsound.Cut()
	if(!wielded)
		icon_state = "chainsaw0"
		hitsound = list('sound/jbsounds/chainsaw_inactive.ogg')
		processing_items.Remove(src)
	else
		icon_state = "chainsaw1"
		hitsound = list('sound/jbsounds/chainsaw_attack.ogg')
		processing_items.Add(src)

	if(blood_DNA)
		clean_blood()
		add_blood(user)

/obj/item/weapon/twohanded/chainsaw/process()
	if(ismob(loc))	playsound(src.loc, 'sound/jbsounds/chainsaw_idle.ogg', 30, 0)

/*BILLHOOK*/
/obj/item/weapon/twohanded/billhook
	name = "billhook"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "billhook"
	desc = "Only rusted to an intimidating degree, functionality completely intact."
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	attack_type = "BLADE"
	w_class = 4.0
	force = 7.0
	force_unwielded = 7.0
	force_wielded   = 11.0
	throwforce = 12.0
	throw_speed = 1
	throw_range = 5

/*SWITCHBLADE KNIFE*/
/obj/item/weapon/switchblade
	name = "switchblade knife"
	desc = "No one can say no to a blade, or perfectly coifed hair."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "switchblade0"
	var/state = 0.0
	w_class = 1
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_blade.ogg')
	attack_type = "BLADE"
	force = 0.0

/obj/item/weapon/switchblade/comb/state = 2

/obj/item/weapon/switchblade/attack_self(mob/user as mob)
	switch(state)
		if(0)
			src.state = 1.0
			src.force = 8.0
			user.visible_message("[SRED][chaticon(user)] flicks [src]![_S]")
			playsound(src.loc, 'sound/jbsounds/switchblade.ogg', 50, 0)
		if(1)
			src.state = 0.0
			src.force = 0.0
			attack_verb = list("stabbed", "slashed")
			user.visible_message("[SBLU][chaticon(user)] flicks [src].[_S]")
			playsound(src.loc, 'sound/jbsounds/switchblade_off.ogg', 50, 0)
		if(2)
			src.state = 3.0
			src.force = 0.0
			src.name = "switchblade comb"
			user.visible_message("[SRED][chaticon(user)] flicks [src]![_S]")
			playsound(src.loc, 'sound/jbsounds/switchblade.ogg', 50, 0)
		if(3)
			src.state = 2.0
			src.force = 0.0
			src.name = "switchblade knife"
			user.visible_message("[SBLU][chaticon(user)] flicks [src].[_S]")
			playsound(src.loc, 'sound/jbsounds/switchblade_off.ogg', 50, 0)
	src.w_class = ((src.state == 1 || src.state == 3) ? 3 : 1)
	src.icon_state = "switchblade[state == 2 ? "0" : state]"
	if(src.blood_DNA)
		src.clean_blood()
		src.add_blood(user)
	user.update_clothing()
	return

/obj/item/weapon/switchblade/attack(mob/M as mob, mob/user as mob, def_zone, params)
	switch(state)
		if(0,2)
			user.visible_message("[SRED][chaticon(user)] threatens [chaticon(M)] with [src]![_S]")
		if(1)
			..()
		if(3)
			var/A = parse_zone(user.zone_sel.selecting)
			if(user.zone_sel.selecting == "head")
				if(M == user)	user.visible_message("[SBLU][chaticon(user)] combs [his(user)] hair.[_S]")
				else			user.visible_message("[SBLU][chaticon(user)] combs [chaticon(M)]'s hair.[_S]")
			else
				if(M == user)	user.visible_message("[SRED][chaticon(user)] tries to comb [his(user)] [A] hair.[_S]")
				else			user.visible_message("[SRED][chaticon(user)] tries to comb [chaticon(M)]'s [A] hair.[_S]")
	return

/*BASEBALL BAT*/
/obj/item/weapon/twohanded/bat
	name = "baseball bat"
	desc = "No one's running home after a solid bash from this."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bat"
	attack_verb = list("bludgeoned", "struck", "clubbed", "clobbered")
	hitsound = list('sound/jbsounds/blunt1.ogg','sound/jbsounds/blunt2.ogg','sound/jbsounds/blunt3.ogg')
	dropsound = list('sound/jbsounds/drop_wood.ogg')
	attack_type = "BLUNT"

	force = 4.0
	force_unwielded = 4.0
	force_wielded   = 7.0
	throwforce = 10.0

/*METAL BASEBALL BAT*/
/obj/item/weapon/twohanded/bat/metal
	desc = "You can barely make out a faded signature on the bottom of the handle."
	icon_state = "bat_metal"
	hitsound = list('sound/jbsounds/axe1.ogg','sound/jbsounds/metal2.ogg','sound/jbsounds/metal3.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	force = 6.0
	force_unwielded = 6.0
	force_wielded   = 9.0
	throwforce = 12.0

/*BENT PIPE*/
/obj/item/weapon/twohanded/bentpipe
	name = "bent pipe"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bentpipe"
	desc = "Precisely what you want to lay."
	attack_verb = list("piped", "struck", "smacked")
	hitsound = list('sound/jbsounds/axe1.ogg','sound/jbsounds/metal2.ogg','sound/jbsounds/metal3.ogg')
	dropsound = list('sound/jbsounds/drop_pipe1.ogg','sound/jbsounds/drop_pipe2.ogg','sound/jbsounds/drop_pipe3.ogg')
	attack_type = "BLUNT"

	force = 7.0
	force_unwielded = 7.0
	force_wielded   = 10.0

/*AXE*/
/obj/item/weapon/twohanded/axe
	name = "axe"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "axenew"
	desc = "Someone's ticket to heaven."
	w_class = 4
	hitsound = list('sound/jbsounds/axe1.ogg','sound/jbsounds/axe2.ogg','sound/jbsounds/axe3.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')
	attack_type = "CUT"

	force = 10.0
	force_unwielded = 10.0
	force_wielded   = 13.0
	throwforce = 13.0


/*SHINAI*/
/obj/item/weapon/twohanded/shinai
	name = "shinai"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "shinai"
	desc = "Made of Bamboo, your swings will be thoroughly tested. Ready?"
	w_class = 4
	hitsound = list('sound/jbsounds/blunt1.ogg','sound/jbsounds/blunt2.ogg','sound/jbsounds/blunt3.ogg')
	dropsound = list('sound/jbsounds/drop_shinai.ogg')
	attack_type = "BLUNT"

	force = 5.0
	force_unwielded = 5.0
	force_wielded   = 8.0
	throwforce = 8.0


/*PLANK & NAILS & HAMMER -- CONSTRUCTION*/

/*HAMMERKIND*/
/obj/item/weapon/hammer
	name = "claw hammer"
	desc = "If all you have is a hammer, everything looks like a nail."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "hammer"
	hitsound = list('sound/jbsounds/hammer1.ogg','sound/jbsounds/hammer2.ogg','sound/jbsounds/hammer3.ogg','sound/jbsounds/hammer4.ogg')
	dropsound = list('sound/jbsounds/drop_big.ogg')

	attack_type = "BLUNT"
	w_class = 4
	force = 5.0
	throwforce = 7.0

/obj/item/weapon/hammer/attackby(obj/item/I as obj, mob/user as mob)
	if (istype(I,/obj/item/weapon/nails))
		if(icon_state == "hammer_nails")
			user << "[SRED]You're already holding nails with [src].[_S]"
			return
		var/obj/item/weapon/nails/N = I
		icon_state = "hammer_nails"
		name = "claw hammer & nails"
		user << "[SBLU]You combine the nails and hammer.[_S]"
		user.drop_from_slot(N)
		del(N)
		return
	..()

/obj/item/weapon/hammer/attack_self(mob/user as mob)
	if(icon_state == "hammer_nails")
		icon_state = "hammer"
		name = "claw hammer"
		user << "[SBLU]You drop the nails on the floor.[_S]"
		new/obj/item/weapon/nails(get_turf(src))
		return
	..()

/obj/item/weapon/hammer/afterattack(atom/target, mob/user , flag)
	if(istype(target, /obj/item))
		var/obj/item/I = target
		var/remove_nails = 0

		if((I.icon_state in list("bat","bat_metal","plank")) && src.icon_state == "hammer_nails") //checks icon_state not type
			I.icon = initial(I.icon)
			I.icon_state = "[I.icon_state]_nails"
			I.name = "nailed [I.name]"
			I.force += 2
			if(istype(I,/obj/item/weapon/twohanded))
				var/obj/item/weapon/twohanded/TH = I
				TH.force_wielded   += 2
				TH.force_unwielded += 2
		else if((I.icon_state in list("bat_nails","bat_metal_nails","plank_nails")) && src.icon_state == "hammer")	remove_nails = 1
		else return

		if(remove_nails)
			user << "[SBLU]You pry the nails off [I].[_S]"
			src.icon_state = "hammer"
			src.name = "claw hammer"
			new/obj/item/weapon/nails(get_turf(src))
			I.icon = initial(I.icon)
			I.icon_state = initial(I.icon_state)
			I.name = initial(I.name)
			I.force = initial(I.force)
			if(istype(I,/obj/item/weapon/twohanded))
				var/obj/item/weapon/twohanded/TH = I
				TH.force_wielded   = initial(TH.force_wielded)
				TH.force_unwielded = initial(TH.force_unwielded)
		else
			src.icon_state = "hammer"
			src.name = "claw hammer"
			user << "[SGRN]You carefully craft \a [I].[_S]"

		if(I.blood_DNA)
			I.clean_blood()
			I.add_blood(user)
		return

/*TOUGH AS NAILS*/

/obj/item/weapon/nails
	name = "steel nails"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "nails"
	desc = "Some aspire to be as tough as them, others eat them for breakfast."
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	hitsound = list('sound/jbsounds/atk_shard1.ogg','sound/jbsounds/atk_shard2.ogg','sound/jbsounds/atk_shard3.ogg')

	throwforce = 9.0

/obj/item/weapon/nails/HasEntered(AM as mob|obj)
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		playsound(src.loc, 'sound/effects/glass_step.ogg', 50, 1)
		var/datum/organ/external/affecting = H.organs[pick("l_foot", "r_foot")]
		affecting.take_damage(rand(5,20), 0)
		H.UpdateDamageIcon()
		H.updatehealth()
		H.visible_message("[SRED][H] steps on [src]![_S]")
	..()

/*2X4*/

/obj/item/weapon/twohanded/plank
	name = "2x4"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "plank"
	desc = "This isn't the time for math."
	w_class = 4
	attack_type = "BLUNT"
	hitsound = list('sound/jbsounds/hammer3.ogg','sound/jbsounds/hammer4.ogg','sound/jbsounds/generic4.ogg')
	dropsound = list('sound/jbsounds/drop_big.ogg')

	force = 4.0
	force_unwielded = 4.0
	force_wielded   = 6.0
	throwforce = 6.0

/*2X4 CONTINUATION*/

/obj/barricade
	name = "plank barricade"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "barricade"
	desc = "For keeping them out or for keeping you in."
	density = 1
	anchored = 1.0
	layer = 3.1
	var/health = 200

/obj/barricade/attackby(obj/item/weapon/W, mob/user, params)
	..()
	var/damage = W.force
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		damage += floor(H.get_stat("POW")/5)
	health -= damage
	if(istype(W,/obj/item/weapon/twohanded/axe) || istype(W,/obj/item/weapon/twohanded/chainsaw) || \
		istype(W,/obj/item/weapon/twohanded/crowbar))	health = -500
	if(health <= 0)
		src.visible_message("[SRED]<B>[chaticon(user)] [pick("destroys","breaks","tears down","dismantles")] [src]!</B>[_S]")
		if(istype(W,/obj/item/weapon/twohanded/crowbar))
			var/obj/item/I = new/obj/item/weapon/twohanded/plank(src.loc)
			I.icon_state = "plank_nails"
			I.name = "nailed 2x4"
			I.force += 2
		del(src)
		return
/*CONSTRUCTION END*/

/*BROOM*/
/obj/item/weapon/twohanded/broom
	name = "broom"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "broom"
	desc = "Some say there was a woman riding this? Isn't that exciting to think?"
	attack_type = "BLUNT"
	attack_verb = list("bludgeoned", "struck", "clubbed", "clobbered")
	hitsound = list('sound/jbsounds/blunt1.ogg','sound/jbsounds/blunt2.ogg','sound/jbsounds/blunt3.ogg')
	dropsound = list('sound/jbsounds/drop_broom1.ogg','sound/jbsounds/drop_broom2.ogg','sound/jbsounds/drop_broom3.ogg')
	w_class = 4.0

	force = 1.0
	force_unwielded = 1.0
	force_wielded   = 6.0
	throwforce = 8.0
	change_icon_state = "broom2"

/obj/item/weapon/twohanded/broom/afterattack(atom/target, mob/user as mob)
	if(istype(target,/obj/item) && istype(target.loc,/turf))
		user.visible_message("[SBLU][user] sweeps the [target.name].[_S]","[SGRN]You sweep \the [target.name].[_S]")
		if(!anchored) step(target,get_dir(user,src))
	return

/*MOP*/
// MOP
/obj/item/weapon/twohanded/mop
	desc = "You feel an urge to clean the whole world, but the classroom floor is a good start."
	name = "mop"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "mop"
	dropsound = list('sound/jbsounds/drop_broom1.ogg','sound/jbsounds/drop_broom2.ogg','sound/jbsounds/drop_broom3.ogg')
	attack_type = "BLUNT"
	flags = FPRINT | TABLEPASS
	w_class = 4.0

	force = 0.0
	force_unwielded = 0.0
	force_wielded   = 6.0
	throwforce = 8.0
	change_icon_state = "mop2"

/obj/item/weapon/twohanded/mop/New()
	var/datum/reagents/R = new/datum/reagents(5)
	reagents = R
	R.my_atom = src

/obj/item/weapon/twohanded/mop/afterattack(atom/A, mob/user as mob)
	if (src.force) playsound(user.loc, pick('sound/jbsounds/blunt1.ogg','sound/jbsounds/blunt2.ogg','sound/jbsounds/blunt3.ogg'), 50)

	if (!src.reagents.total_volume)
		if(istype(A,/obj/item/weapon/rc/glass/bucket))
			var/obj/item/weapon/rc/glass/bucket/B = A
			if(src.reagents.total_volume >= 5)
				user << "[SRED][src] is already wet.[_S]"
				return
			if(B.reagents.total_volume >= 5)
				B.reagents.trans_to(src, 5)
				user << "[SGRN]You dip [src] in [B].[_S]"
				B.reagents.remove_any(5)
			else
				user << "[SRED]There's not enough liquid in [B].[_S]"
			return

		user << "[SRED]Your mop is dry![_S]"
		return

	else
		if (istype(A, /obj/decal/cleanable))
			var/turf/T = get_turf(A)
			A = T
		if (istype(A, /turf/))
			user.visible_message("[SBLU][chaticon(user)] mops [chaticon(A)].[_S]")

			if(src.reagents.has_reagent("water"))
				for(var/obj/decal/cleanable/C in A)
					if(!do_after(user,40))	return
					del(C)
				for(var/X in A.overlays)	if(X:name == "stain")	A.overlays.Remove(X)

			src.reagents.reaction(A,1,10)
			src.reagents.remove_any(1)
	return

/*GETAWAY SMOKE BOMB*/
/obj/item/weapon/smokebomb
	name = "smoke bomb"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "smokebomb"
	desc = "Ancient technology perfected for modern getaways."
	hitsound = list('sound/jbsounds/atk_tap.ogg')

	w_class = 2.0
	throwforce = 10.0

/obj/item/weapon/smokebomb/throw_impact(atom/hit_atom)
	if(thrower && iscarbon(thrower))
		if(thrower.invisibility == INVISIBILITY_INVIS)
			thrower << "[SRED]The smoke bomb malfunctions and undoes itself.[_S]"
			del(src)
			return
		var/INV = thrower.invisibility
		thrower << "[SGRN]<B>The smoke bomb makes you temporarily invisible to the naked eye!</B>[_S]"
		thrower.invisibility = INVISIBILITY_INVIS
		thrower.alpha = 85

		src.invisibility = INVISIBILITY_INVIS
		src.name = ""
		src.mouse_opacity = 0
		src.anchored = 1

		var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
		S.set_up(5,0,src.loc,null)
		S.start()

		sleep(80)
		if(thrower)
			thrower.invisibility = INV
			thrower.alpha = 255
			thrower << "[SBLU]<B>You are visible once again.</B>[_S]"
		del(src)
		return

/*LOCKPICK*/
/obj/item/weapon/lockpick
	name = "lockpick"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "lockpick"
	w_class = 1.0
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	hitsound = list('sound/jbsounds/atk_tin1.ogg','sound/jbsounds/atk_tin2.ogg','sound/jbsounds/atk_tin3.ogg')

	throwforce = 6.0

/*CHLORAL FLASK*/
/obj/item/weapon/rc/glass/bottle/chloral
	name = "chloral hydrate bottle"
	desc = "A small, inconspicuous bottle."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle18"
	amount_per_transfer_from_this = 5
	reagent_size_initial = 30
	chemicals_to_add = list("knockout_potion"=30)

/*PADDLE*/
/obj/item/weapon/twohanded/paddle
	name = "principal's paddle"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "paddle"
	desc = "Strength through discipline."
	attack_verb = list("paddled", "spanked", "smacked", "whooped", "disciplined")
	hitsound = list('sound/jbsounds/H/spank1.ogg')
	dropsound = list('sound/jbsounds/drop_wood.ogg')

	force = 0.0
	force_unwielded = 0.0
	force_wielded   = 0.0
	throwforce = 8.0

/*NEVADA-TAN*/
/obj/item/weapon/boxcutter
	name = "boxcutter"
	desc = "A Girl's best friend."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "boxcutter"
	w_class = 1
	hitsound = list()
	dropsound = list('sound/jbsounds/drop_blade.ogg')
	attack_verb = list("cut", "diced", "grazed")
	attack_type = "CUT"
	force = 0.0

/obj/item/weapon/boxcutter/attack_self(mob/user as mob)
	src.force = (src.force) ? 0.0 : 7.0
	src.icon_state = "boxcutter[(src.force) ? "1" : ""]"
	src.hitsound = (src.force) ? list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg') : list()
	user.update_clothing()
	user.visible_message("[SRED][chaticon(user)] extends <B>[src]</B>![_S]")
	playsound(src.loc, 'sound/jbsounds/boxcutter.ogg', 50, 0)
	return

/obj/item/weapon/boxcutter/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(!src.force)
		user.visible_message("[SRED][chaticon(user)] threatens [chaticon(M)] with <B>[src]</B>![_S]")
	else ..()
	return

/*MAKESHIFT - SPEAR*/
/obj/item/weapon/twohanded/spear
	name = "spear"
	desc = "An improvised appeal to your innate savagery."
	icon_state = "spear"
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')

	attack_type = "BLADE"
	force = 7.0
	force_unwielded = 7.0
	force_wielded   = 9.0
	throwforce = 13.0
	throw_speed = 5
	w_class = 5.0
	change_icon_state = "spear2"

/*MAKESHIFT - SHIV*/
/obj/item/weapon/shiv
	name = "shiv"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "shiv"
	desc = "A crude little pocket knife, likely to break on impact."
	hitsound = list('sound/jbsounds/atk_shard1.ogg','sound/jbsounds/atk_shard2.ogg','sound/jbsounds/atk_shard3.ogg')
	dropsound = list('sound/jbsounds/drop_blade.ogg')

	attack_type = "BLADE"
	force = 6.0
	w_class = 2.0
	throwforce = 9.0

/*
 * Twohanded
 */

/obj/item/weapon/twohanded
	icon = 'icons/obj/JB_objs.dmi'
	var/wielded = 0
	var/force_unwielded = 0
	var/force_wielded = 0
	var/obj/item/weapon/twohanded/offhand/OH
	var/change_icon_state = 0

/obj/item/weapon/twohanded/proc/wield(n as num, mob/user as mob, bk=0)
	wielded = n
	force = (wielded ? force_wielded : force_unwielded)

	if(!wielded)
		remove_offhand(user)
	else
		var/obj/item/weapon/twohanded/offhand/O = new(user)
		OH = O
		O.OG = src
		O.name = "grip on the [name]"
		O.icon = icon
		O.icon_state = icon_state
		if(user.client)	user.client.screen += O
		if(user.hand)	user.r_hand = O
		else			user.l_hand = O
		user.update_clothing()

	if(user == loc)
		if(istype(src,/obj/item/weapon/twohanded/chainsaw))
			if(wielded)
				user.visible_message("[SRED][chaticon(user)] turns [chaticon(src)] on![_S]",\
				"[SRED]You turn [chaticon(src)] on.[_S]")
				playsound(user.loc, 'sound/jbsounds/chainsaw_on.ogg', 70)
			else
				user.visible_message("[SBLU][chaticon(user)] turns [chaticon(src)] off.[_S]",\
				"[SBLU]You turn [chaticon(src)] off.[_S]")
				playsound(user.loc, 'sound/jbsounds/chainsaw_off.ogg', 70)
			return

		if(istype(src,/obj/item/weapon/twohanded/beamkatana))
			if(src.wielded)
				src.icon_state = change_icon_state
				src.w_class = 5.0
				src.hitsound = list('sound/jbsounds/bk_hit1.ogg','sound/jbsounds/bk_hit2.ogg','sound/jbsounds/bk_hit3.ogg')

				if(src.icon_state == "beam_katana1")
					user.visible_message("[SCYA][chaticon(user)] activates the [chaticon(src)]![_S]",\
					"[SCYA]You activate the [chaticon(src)].[_S]")
				else if(src.icon_state == "beam_katana2")
					user.visible_message("[SRED][chaticon(user)] activates the [chaticon(src)]![_S]",\
					"[SRED]You activate the [chaticon(src)].[_S]")
				playsound(user.loc, 'sound/jbsounds/bk_on.ogg', 70)
			else
				src.icon_state = "beam_katana0"
				src.w_class = 1.0
				src.hitsound.Cut()
				if(bk)
					user.visible_message("[SRED]<I>The [chaticon(src)] short-circuits!</I>[_S]")
					playsound(user.loc, 'sound/jbsounds/bk_disarm.ogg', 70)

				else
					user.visible_message("[SBLU][chaticon(user)] deactivates the [chaticon(src)].[_S]",\
						"[SBLU]You deactivate [chaticon(src)].[_S]")
					playsound(user.loc, 'sound/jbsounds/bk_off.ogg', 70)
			user.update_clothing()

			var/obj/O = locate(/obj/item/weapon/twohanded/offhand) in user
			if(O)	O.icon_state = src.icon_state

			return

		if(wielded)
			user.visible_message("[SRED][chaticon(user)] carries [chaticon(src)] with both hands.[_S]",\
			"[SRED]You carry [chaticon(src)] with both hands.[_S]")
		else
			user.visible_message("[SBLU][chaticon(user)] carries [chaticon(src)] with one hand.[_S]",\
			"[SBLU]You carry [chaticon(src)] with one hand.[_S]")

/obj/item/weapon/twohanded/proc/remove_offhand(mob/user)
	if(user && OH)
		user.u_equip(OH)
		if (user.client)	user.client.screen -= OH
		del(OH)

/obj/item/weapon/twohanded/dropped(mob/user as mob)
	wield(0, user)
	if(OH)	remove_offhand(user)
	if(istype(src,/obj/item/weapon/twohanded/offhand))
		var/obj/item/weapon/twohanded/offhand/X = src
		user.u_equip(X)
	..()
	return

/obj/item/weapon/twohanded/pickup(mob/user)
	..()
	wield(0, user)

/obj/item/weapon/twohanded/attack_self(mob/user as mob)
	..()
	if( !wielded && (src == user.l_hand && user.r_hand && user.r_hand != OH) || (src == user.r_hand && user.l_hand && user.l_hand != OH) )
		user << "[SMAG]<I>My other hand must be empty.</I>[_S]"
		return

	if(!wielded && ishuman(user))
		var/mob/living/carbon/human/H = user
		if( (src == H.l_hand && !H.organs["r_hand"]) || (src == H.r_hand && !H.organs["l_hand"]) )
			H << "[SMAG]SHIT! My other hand is missing![_S]"
			return

	wield(!wielded, user)
	if(!istype(src,/obj/item/weapon/twohanded/chainsaw) && !istype(src,/obj/item/weapon/twohanded/beamkatana))
		playsound(src.loc, (wielded ? 'sound/jbsounds/item_wield.ogg' : 'sound/jbsounds/item_unwield.ogg'), 50)
	return

///////////OFFHAND///////////////
/obj/item/weapon/twohanded/offhand
	w_class = 5.0
	layer = 22
	alpha = 150
	name = ""
	item_state = "nothing"
	var/obj/item/weapon/twohanded/OG

/obj/item/weapon/twohanded/offhand/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(OG)			return OG.attack(M, user, def_zone, params)
	else			return ..()

/obj/item/weapon/twohanded/offhand/attack_self(mob/user as mob)
	if(OG)			return OG.attack_self(user)
	else			return ..()

/obj/item/weapon/twohanded/offhand/dropped(mob/user as mob)
	if(OG)			return OG.wield(0, user)
	else			return ..()

/obj/item/weapon/twohanded/offhand/examine()
	if(OG)			return OG.examine()
	else			return ..()
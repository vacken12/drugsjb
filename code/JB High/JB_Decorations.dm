/*SIGNS IN THE HALLS*/
/obj/decal/hallwaysign
	name = "Hallway Sign"
	desc = "\"Pay attention and don't daydream!\"<BR>Tonight that may mean the difference between life and death."
	icon = 'icons/obj/JB_signs.dmi'
	icon_state = null
	density = 0
	anchored = 1.0
	layer = 5

/*WINDOW-LIKE OBJECTS*/
/obj/window/decoration
	health = 100000

	roofgate
		name = "Handrail"
		desc = "It's been hours since it's felt sunlight. The coldness is contagious."
		icon = 'icons/obj/JB_roof.dmi'
		icon_state = "gate up"
		layer = 4.2

	rooffence
		name = "Fence"
		desc = "Seems there really is no way out of here."
		icon = 'icons/obj/JB_roof.dmi'
		icon_state = "bot fence"
		layer = 4.1
		filters = filter(type="drop_shadow", size=1, x=0)

	handrail
		name = "Handrail"
		desc = "I don't think I want to touch it."
		icon = 'icons/turf/JB1.dmi'
		icon_state = "handrail"

/obj/window/decoration/handrail/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover, /obj/beam))	return 1
	if (src.dir == SOUTHWEST || src.dir == SOUTHEAST || src.dir == NORTHWEST || src.dir == NORTHEAST)	return 1
	if(get_dir(loc, target) == dir)	return !density
	else							return 1

/*ROOF FENCE + GATE CONTINUATION*/
/obj/decal/rooffence
	name = "Fence"
	desc = "Seems there really is no way out of here."
	icon = 'icons/obj/JB_roof.dmi'
	icon_state = "mid fence"
	anchored = 1.0
	density = 0.0
	layer = 4.1
	filters = filter(type="drop_shadow", size=1, x=0)

/*ROOF FENCE + GATE CONTINUATION*/
/obj/decal/schoolgate
	name = "school gate"
	desc = "Seems there really is no way out of here."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "gate"
	anchored = 1.0
	density = 1.0
	layer = 4.1
	filters = filter(type="drop_shadow", size=1, x=0)

/*TEACHER*/
/obj/decal/teachers_body
	name = "Sensei's corpse"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "OH TEACHER"
	desc = ""
	anchored = 0.0
	density = 1.0
	layer = MOB_LAYER
	examine()
		if(ticker && ticker.mode && ticker.mode.teacher_name)
			src.name = "[ticker.mode.teacher_name]-Sensei's corpse"
			var/examine = "That's [ticker.mode.teacher_name]-Sensei..."
			if(ishuman(usr))
				var/mob/living/carbon/human/H = usr
				var/list/cods = list("he shows signs of strangulation","his neck is bent at an unnatural angle","there are multiple cuts \
on his suit jacket","there are multiple dents in face","his jugular has been sliced almost surgically","his ears and nose have been \
removed","there's been a botched decapitation attempt","a mysterious red string fell out of his pocket","his position seems to have been \
tampered with","the blood is fake")
				var/list/exas = list("I never liked him, anyway.","W-why?! Who could've done this?!","After what he did to that girl, he had \
it coming.","M-my favourite teacher!","Why would anyone do this?!","He was always pretty strict, but this is too far.","...I can see why \
someone would've done this.","How did this happen? He was very popular with the girls...","He was the nicest teacher in the school..!","I bet \
one of the guys did this!","He deserved it.")
				examine = exas[((text2ascii(H.real_name) + text2ascii(ticker.mode.teacher_name)) % 10)+1]
				if(H.get_stat("INT") >= 13 && get_dist(src, H) <= 1)
					examine += "<BR>Upon further inspection, [SRED][cods[((text2ascii(ticker.mode.teacher_name)) % 10) + 1]][_S]."
				if(H.mind && H.mind.special_role == "traitor")				examine = "Moron. Should've stayed out of the way."
				else if(H.mind && H.mind.accomplice_to)						examine = "I-I had no say in the matter..."
				else if(H.mind && H.mind.special_role == "ITBE Operative")	examine = "Can't make an omelette without killing a few people."
				else if(H.mind && H.mind.special_role == "Parasite")		examine = "A real shame his structure was incompatible."
			..()
			usr << "<I>[examine]</I>"
			return
		else	..()
	Move()
		..()
		if(prob(5))
			var/obj/decal/cleanable/blood/B = new /obj/decal/cleanable/blood(get_turf(src))
			weak_shake(B)
			playsound(src, 'sound/jbsounds/blood_spill.ogg', 60)
		return

/*TEACHER'S DESK*/
/obj/table/teachers
	name = "Teacher's Desk"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "TDesk"
	desc = "Perfect wood finishing. What else can you finish on it?"
	dir = WEST
	filters = filter(type="drop_shadow", size=1, x=0)

/obj/table/teachers/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover, /obj/beam))	return 1
	if(air_group || (height==0))	return 1
	if(get_dir(loc, target) == dir)	return 0
	else return 1

	if (mover.flags & 2)	return 1
	else	return 0

/*NATIONAL FLAG IN PRINCIPAL'S OFFICE*/
/obj/decal/flagpole
	name = "flag pole"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "flagpole"
	desc = "You don't like how flaccid the flag looks compared to the ones on the wall."
	density = 1
	anchored = 1.0

/obj/decal/flag
	name = "flag"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "flag"
	desc = "The rising sun beautifully illuminates this school even in its darkest hours."
	anchored = 1.0

/*OUTLET*/
/obj/decal/outlet
	name = "outlet"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "outlet"
	desc = "Probably not powered, but you don't have a fork to check."
	anchored = 1.0
	filters = filter(type="drop_shadow", size=1, x=0)

/*WALL POSTERS*/
/obj/decal/wallpicture
	icon = 'icons/obj/JB_objs.dmi'
	density = 1
	anchored = 1.0

	portrait
		name = "principal's portrait"
		icon_state = "wallpicture1"
		desc = "JB-Kouchou."

	periodic
		name = "The Periodic Table"
		icon_state = "periodictable"
		desc = "Too many elements to keep track of. You'd rather stick to just Helium, Tantalium and Iodine."

	scroll
		name = "Scroll"
		icon_state = "scrolltop"
		desc = "Teachings so wise and ancient that the kanji is completely foreign to you."

/*INFIRMARY CURTAINS*/
/obj/decal/curtains
	name = "curtains"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "curtains0"
	desc = "Peek-a-boo!"
	gender = PLURAL
	density = 0.0
	anchored = 1.0
	alpha = 235
	layer = MOB_LAYER+0.1
	var/open = 1.0

/obj/decal/curtains/attack_hand(mob/user as mob)
	if(icon_state == "curtainsbar")	return
	open = !open
	icon_state = "curtains[!open]"
	playsound(loc, open ? 'sound/jbsounds/curtains_close.ogg' : 'sound/jbsounds/curtains_open.ogg', 50)
	return

/obj/decal/curtains/HasEntered(AM as mob|obj)
	if(ishuman(AM) && !open)
		var/mob/living/carbon/human/H = AM
		if(!H.lying)	src.attack_hand(AM)
	..()

/*FIRE EXTINGUISHER HOLDER*/
/obj/decal/holder
	name = "fire extinguisher holder"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "extinguisherbase"
	desc = "What do I care?"
	density = 1
	anchored = 1.0
	layer = 2.99
	New()
		..()
		overlays += new/image(icon, src.loc, icon_state, 3.2, NORTH)

/obj/decal/holder/attackby(obj/item/I as obj, mob/user as mob)
	if(istype(I,/obj/item/weapon/armblade))	return
	if(user.a_intent == "help")
		user.drop_from_slot(I)
		I.loc = src.loc
		return
	else
		..()

/*SHINAI WALL MOUNT*/
/obj/decal/shinaimount
	name = "shinai mount"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "shinaimount1"
	density = 0
	anchored = 1.0
	pixel_y = 32
	var/obj/item/weapon/twohanded/shinai/blade

	New()
		..()
		src.blade = new/obj/item/weapon/twohanded/shinai(src)

/obj/decal/shinaimount/attackby(obj/item/I as obj, mob/user as mob)
	if(istype(I,/obj/item/weapon/twohanded/shinai) && !src.blade)
		user.visible_message("[SBLU][chaticon(user)] puts [chaticon(I)] in [src].[_S]")
		user.approach_animation(src)
		user.drop_from_slot(I)
		I.loc = src
		src.blade = I
		src.icon_state = "shinaimount[!isnull(blade)]"
		playsound(get_turf(src), 'sound/jbsounds/shinaimount.ogg', 45)
		return
	..()

/obj/decal/shinaimount/attack_hand(mob/user as mob)
	if(blade)
		user.visible_message("[SBLU][chaticon(user)] takes [chaticon(blade)] out from [src].[_S]")
		blade.loc = src.loc
		blade.attack_hand(user)
		blade = null
		src.icon_state = "shinaimount[!isnull(blade)]"
		return
	..()

/*GYM, BASKETBALL*/
/obj/decal/basketballcourt
	name = ""
	icon = 'icons/turf/floors.dmi'
	icon_state = "bball0"
	layer = 2.009
	anchored = 1
	density  = 0
	mouse_opacity = 0

/obj/decal/basketballhoop
	name = "basketball hoop"
	desc = "A hole through which many balls pass."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "hoop"
	layer = 9
	anchored = 1
	density = 0
	pixel_y = 32

/obj/decal/basketballhoop/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if (istype(mover,/obj/item) && mover.throwing)
		var/obj/item/I = mover
		if(istype(I, /obj/item/weapon/dummy) || istype(I, /obj/beam))	return
		if(prob(50))
			I.loc = src.loc
			visible_message("[SGRN]<I>[I] lands in [src]!</I>[_S]", 3)
			playsound(src.loc, 'sound/jbsounds/basketballwin.ogg', 65)
		else
			visible_message("[SRED]<I>[I] bounces off of [src]'s rim!</I>[_S]", 3)
			playsound(src.loc, 'sound/jbsounds/basketballfail.ogg', 65)
		I.throwing = 0
		return 0
	else
		return ..(mover, target, height, air_group)


/obj/decal/basketballpole
	name = "basketball pole"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "pole"
	anchored = 1
	density = 0

/obj/item/weapon/basketball
	name = "basketball"
	desc = "If you can't slam with the best, then jam with the rest.<BR>-<B>Hideaki Anno</B>"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "basketball"
	hitsound = list('sound/jbsounds/basketballattack.ogg')
	dropsound = list('sound/jbsounds/basketballbounce.ogg')
	w_class = 4
	throwforce = 3.0

/obj/item/weapon/basketball/pickup(mob/user)
	..()
	if(istype(user,/mob/living/carbon))
		if(!istype(src,/obj/item/weapon/basketball/beachball))	processing_items.Add(src)
		var/mob/living/carbon/C = user
		C.throw_mode_on()

/obj/item/weapon/basketball/dropped(mob/user)
	processing_items.Remove(src)

/obj/item/weapon/basketball/process()
	if(ismob(loc))	playsound(src.loc, 'sound/jbsounds/basketballbounce.ogg', 50, 1)

/obj/item/weapon/basketball/throw_impact(atom/hit_atom)
	if(ishuman(hit_atom))
		var/mob/living/carbon/human/H = hit_atom
		if (!H.in_throw_mode && !H.equipped())	H.throw_mode_on()
	..()


/*BEACH BALL*/

/obj/item/weapon/basketball/beachball
	name = "pool ball"
	desc = "This one doesn't actually go in any holes."
	icon_state = "beachball"
	throwforce = 0.0
	hitsound = list('sound/jbsounds/atk_clothes1.ogg','sound/jbsounds/atk_clothes2.ogg','sound/jbsounds/atk_clothes3.ogg')
	dropsound = list('sound/jbsounds/drop_verylight.ogg')

	dropped(mob/user)
		return

	process()
		return

/*MISC. OVERLAYS*/
/obj/overlay/dehumanize
	layer = 900
	screen_loc = "SOUTH,WEST"
	maptext_width  = 480
	maptext_height = 480

/obj/overlay/lightning
	icon = 'icons/effects/tile_effects.dmi'
	icon_state = "lightning"
	layer = 6.89

/obj/overlay/door_knock
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "door_knock"
	layer = 3.01

/obj/overlay/window_knock
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "door_knock"
	layer = 6.95

/obj/overlay/poof
	icon = 'icons/mob/mob.dmi'
	icon_state = "blank"
	layer = 10

	New()
		..()
		flick("poof", src)
		spawn(6)
			del(src)
			return

/*MAPPING*/
obj/wall_divider
	icon = 'icons/turf/JB1.dmi'
	icon_state = "wall1div"
	mouse_opacity = 0
	name = ""
	layer = 2.01
	anchored = 1.0

obj/wall_transparent
	icon = 'icons/turf/JB1.dmi'
	icon_state = "wall1"
	density = 1
	opacity = 0
	alpha = 210
	mouse_opacity = 0
	name = ""
	layer = 6.9
	anchored = 1.0

/*COURTYARD DECO*/
/obj/decal/flowers
	name = "flowers"
	desc = "Stop and smell the roses. Now."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "flowers"
	anchored = 1
	filters = filter(type="drop_shadow", size=1, x=0)

	HasEntered(AM as mob|obj)
		if(ishuman(AM) && icon_state == "flowers")	weak_shake(src)
		..()

/obj/decal/bush
	name = "bush"
	desc = "Not to be confused with your female classmates'."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bush"
	anchored = 1
	layer = 4.099
	New()
		..()
		dir = pick(cardinal)
	attackby(obj/item/I as obj, mob/user as mob)
		if (istype(I,/obj/item/weapon/pliers))	dir = SOUTHWEST
		..()
	HasEntered(AM as mob|obj)
		if(ishuman(AM))
			weak_shake(src)
			if(prob(40))
				var/mob/living/carbon/human/H = AM
				var/t = pick("chest","chest","chest","chest","head","l_arm","r_arm","l_hand","r_hand")
				if(H.organs[t])
					var/datum/organ/external/rf = H.organs[t]
					rf.take_damage(rand(0,2), 0, light=1)
					H.UpdateDamageIcon()
					H.updatehealth()
					H << "[SMAG]<I>[pick("OW!","SHIT!","Damn thorns!","DAMNIT!","Owww!!","Ow!")]</I>[_S]"
		..()

/obj/decal/statue
	name = "statue of ...?"
	desc = "A silent witness."
	icon = 'icons/obj/JB_statue.dmi'
	icon_state = "statue"
	anchored = 1
	density = 1
	opacity = 1
	layer = 5

/obj/decal/zabuton
	name = "zabuton"
	desc = "Shut up and get on your knees."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "seat"

/obj/decal/telephone
	name = "telephone"
	desc = "The cord's been cut. Don't even bother."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "telephone"
	anchored = 1


/obj/decal/tree
	name = "tree"
	icon = 'icons/obj/JB_tree.dmi'
	icon_state = "treeAUTUMN"
	desc = "A very pleasant place to hang."
	anchored = 1
	density = 1
	opacity = 0
	layer = 5
	pixel_x = -32

	sakura
		name = "sakura tree"
		icon_state = "tree"
		desc = "Despite everything, love still manages to bloom."

	New()
		..()
		if(!istype(src,/obj/decal/tree/sakura))	src.dir = pick(cardinal)

/obj/decal/cleanable/goo
	name = "cum"
	desc = "What has this school come to?"
	icon_state = "cum"
	icon = 'icons/obj/JB_objs.dmi'
	density = 0
	anchored = 1
	layer = 2

/obj/decal/cleanable/egg_smudge
	name = "smashed egg"
	desc = "Seems like this one won't hatch."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "smashed_egg"
	density = 0
	anchored = 1
	layer = 2

	New()
		..()
		dir = pick(cardinal)
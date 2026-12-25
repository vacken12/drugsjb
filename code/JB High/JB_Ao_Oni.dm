/client/proc/ao_oni()
	set category = "Admin"
	set name = "Demon Form"

	var/mob/M = src.mob

	if(istype(M,/mob/ao_oni))		return
	if(istype(M,/mob/new_player))	return

	if (M.monkeyizing)	return
	M.update_clothing()
	M.monkeyizing = 1
	M.canmove = 0
	M.icon = null
	M.invisibility = 101
	for(var/obj/item/W in src)
		M.u_equip(W)
		src.screen -= W
		if (W)	del(W)
	for(var/obj/screen/S in src.screen)	del(S)
	for(var/t in M.organs)	del(M.organs[t])

	var/mob/ao_oni/O = new /mob/ao_oni( M.loc )

	O.name = "Demon"
	O.sight |= SEE_TURFS
	src.mob = O
	O.loc = M.loc
	var/obj/screen/appear/A = new/obj/screen/appear(O)
	O.client.screen += A
	O.button = A
	O.verbs += /mob/ao_oni/proc/Appear
	O.verbs += /mob/ao_oni/proc/Change_Modes
	O.cooldown = 150
	O.last_special = world.time
	del(M)
	return

/mob/ao_oni
	icon = 'icons/mob/aooni.dmi'
	icon_state = "aooni"
	anchored = 1.0
	density = 0.0
	layer = 6.99
	pixel_x = -48
	invisibility = INVISIBILITY_AO_ONI
	see_invisible = SEE_INVISIBLE_LIVING
	alpha = 0
	mouse_opacity = 0
	a_intent = "hurt"
	m_intent = "run"
	var/obj/screen/button = null
	var/cooldown = 50
	var/time = 25

/mob/ao_oni/proc/Change_Modes()
	set category = "Ao Oni"
	if (!invisibility)	return

	var/AO = input(usr,"Choose your form.","Change Modes",null) as null|anything in list("Ao Oni","Fuwatti","Squatto","Kuro Oni")

	if(AO)
		src << "[SCYA][AO] Mode <B>ENABLED</B>[_S]"
		src.verbs -= /mob/ao_oni/proc/Fuwatti_Sprint
		switch(AO)
			if("Ao Oni")	src.icon = 'icons/mob/aooni.dmi'
			if("Squatto")	src.icon = 'icons/mob/aooni3.dmi'
			if("Fuwatti")
				src.verbs += /mob/ao_oni/proc/Fuwatti_Sprint
				src.icon = 'icons/mob/aooni2.dmi'
			if("Kuro Oni")	src.icon = 'icons/mob/aooni4.dmi'

/mob/ao_oni/proc/Fuwatti_Sprint()
	set category = "Ao Oni"

	if(world.time <= last_special)	return
	src.last_special = world.time+24
	canmove = 0
	sleep(8)
	for(var/I = 0, I < 10, I++)
		step(usr,usr.dir,48)
		sleep(I%2)
	canmove = 1

/mob/ao_oni/proc/Appear()
	set category = "Ao Oni"
	if(cooldown > 0)
		src << "<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=4>NOT YET.</FONT></I></B>"
		return
	for(var/mob/living/carbon/human/H in view(src))
		if(H.stat > 0 || H.sleeping || H.paralysis)	continue
		src << "<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=4>NOT IN THEIR PRESENCE.</FONT></I></B>"
		return
	invisibility = INVISIBILITY_VIS
	density = 1.0
	alpha = 255

	button.invisibility = 101
	button.mouse_opacity = 0
	button.alpha = 0
	cooldown = initial(src.cooldown)

/mob/ao_oni/proc/Disappear()
	invisibility = INVISIBILITY_AO_ONI
	density = 0.0
	alpha = 0

	time = initial(src.time)

	button.invisibility = 0
	button.mouse_opacity = 1
	button.alpha = 255

	for(var/mob/living/carbon/human/H in view(src))
		if(H.stat > 0 || H.sleeping || H.paralysis)	continue
		src << "[SRED]<B><I>You get a cooldown penalty for disappearing in the presence of the Students.</I></B>[_S]"
		cooldown += 240
		return

/mob/ao_oni/movement_delay()
	return -1

/mob/ao_oni/Stat()
	..()
	statpanel("Status")
	if(invisibility == INVISIBILITY_AO_ONI)	stat(null, "I can reappear in [cooldown] seconds.")
	else									stat(null, "I have [time] seconds to chase them down.")

/mob/ao_oni/Life()
	..()
	if(invisibility == INVISIBILITY_AO_ONI)
		cooldown = max(0,cooldown-1)
	else
		time = max(0,time-1)
		for(var/mob/M in view(src))
			if(world.time > M.music_lastplayed)
				M.music_lastplayed = world.time + 205
				M << 'sound/jbsounds/aoonitheme.ogg'
		if(time <= 0)	Disappear()

/atom/proc/attack_ao_oni(mob/user as mob)
	if(istype(src,/obj/table) || istype(src,/obj/stool) || istype(src,/obj/clock))
		shake_animation(src)
		playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
		src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=[rand(3,6)]>BANG</FONT></I></B>")
		if(prob(rand(30,40)))
			del(src)
			return
	return

/obj/machinery/door/unpowered/attack_ao_oni(mob/user as mob)
	if (src.operating)	return

	if(locate(/obj/barricade) in src.loc)
		playsound(src.loc, 'sound/jbsounds/key3.ogg', 50, 0)
		return

	if(src.density)
		if(src.locked && src.password != "")
			playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
			src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=[rand(3,6)]>BANG</FONT></I></B>")
			shake_animation(src)
			if(prob(rand(9,15)))
				src.locked = 0.0
				src.password = ""
				var/obj/item/PL = new/obj/item/weapon/key_padlock(src.loc)
				PL.icon_state = "Padlock"
				PL.name = "padlock"
				PL.desc = "It's been busted open, rendering it useless.."
				return
			return
		src.open()
	else	src.close()

/obj/barricade/attack_ao_oni(mob/user as mob)
	var/damage = rand(7,12)
	shake_animation(src)
	playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
	src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=[rand(3,6)]>BANG</FONT></I></B>")
	health -= damage
	if(health <= 0)
		del(src)
		return

/obj/light/attack_ao_oni(mob/user as mob)
	shake_animation(src)
	playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
	src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=[rand(3,6)]>BANG</FONT></I></B>")
	if(prob(40))	broken()

/obj/light_switch/attack_ao_oni(mob/user as mob)
	src.attack_hand(user)

/obj/window/attack_ao_oni(mob/user as mob)
	if (health > 200 || health <= 0) return
	src.health = max(0, src.health - 5)
	shake_animation(src)
	playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
	src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)] SIZE=[rand(3,6)]>BANG</FONT></I></B>")
	if (src.health <= 0)
		new /obj/item/weapon/shard( src.loc )
		src.density = 0
		del(src)
		return

/mob/living/carbon/human/attack_ao_oni(mob/user as mob)
	var/organ = src.organs[ran_zone("chest")]
	if (istype(organ, /datum/organ/external))
		var/datum/organ/external/temp = organ
		temp.take_damage(rand(55,90), 0)
		shake_animation(src)
		src.lastattacker = user
		playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
		src.visible_message("<B><I><FONT COLOR=[rgb(140,0,140)]>The demon slams [src] into the floor violently!</FONT></I></B>")
		src.UpdateDamageIcon()
		src.updatehealth()


/obj/closet/attack_ao_oni(mob/user as mob)
	if (!src.toggle())	usr << "[SBLU]It won't budge![_S]"

/obj/decal/curtains/attack_ao_oni(mob/user as mob)
	playsound(src.loc, 'sound/jbsounds/aoonislam.ogg', 85, 0)
	del(src)

proc/shake_animation(atom/A)
	if(!A)	return
	if(ismob(A))
		var/mob/M = A
		if(M.client)	M.client.shake(3)
	if (A.pixel_x == 0 && A.pixel_y == 0)
		for(var/i=1, i<=4, i++)	spawn(i)	if(A)	A.set_pix_x_y( (i == 4) ? 0 : rand(-2,2), (i == 4) ? 0 : rand(-2,2) )

proc/weak_shake(atom/A)
	if(!A)	return
	if(ismob(A))
		var/mob/M = A
		if(M.client)	M.client.shake(1)
	if(A.pixel_x == 0 && A.pixel_y == 0)
		var/L = rand(3,4)
		for(var/i=1, i<=L, i++)	spawn(i)	if(A)	A.set_pix_x_y( (i == L) ? 0 : rand(-1,0), (i == L) ? 0 : rand(-1,0) )

client/proc/shake(n)
	if (src.pixel_x == 0 && src.pixel_y == 0)
		for(var/i=1, i<=4, i++)
			spawn(i)
				if(src)
					src.pixel_y = (i == 4) ? 0 : rand(n*-1,n)
					src.pixel_x = (i == 4) ? 0 : rand(n*-1,n)

client/proc/approach(var/toright=0, var/toup=0)
	if (src.pixel_x == 0 && src.pixel_y == 0)
		if(toright)	src.pixel_x -= 1
		else		src.pixel_x += 1
		if(toup)	src.pixel_y += 1
		else		src.pixel_y -= 1
		spawn(1)
			if(src)
				if(toup)	src.pixel_y += 1
				else		src.pixel_y -= 1
				if(toright)	src.pixel_x -= 1
				else		src.pixel_x += 1
			spawn(1)
				if(src)
					src.pixel_x = 0
					src.pixel_y = 0

/obj/screen/appear
	name = "Appear"
	icon = 'icons/mob/aooni.dmi'
	icon_state = "appearbutton"
	screen_loc = "SOUTH,WEST"

/obj/screen/appear/Click()
	if (istype(usr,/mob/ao_oni))
		var/mob/ao_oni/AO = usr
		AO.Appear()
	return
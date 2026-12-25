#define LIGHT_OK 0
#define LIGHT_EMPTY 1
#define LIGHT_BROKEN 2
#define LIGHT_BURNED 3

/obj/light
	name = "light fixture"
	icon = 'icons/obj/lighting.dmi'
	var/base_state = "tube"		// base description and icon_state
	icon_state = "tube1"
	anchored = 1
	layer = 5  					// They were appearing under mobs which is a little weird - Ostaf
	var/on = 0					// 1 if on, 0 if off
	var/brightness_range = 12	// luminosity when on, also used in power calculation
	var/brightness_power = 4
	var/brightness_color = null
	var/status = LIGHT_OK		// LIGHT_OK, _EMPTY, _BURNED or _BROKEN

	var/light_type = /obj/item/weapon/light/tube		// the type of light item
	var/fitting = "tube"
	var/switchcount = 0			// count of number of times switched on/off
								// this is used to calc the probability the light burns out

	var/rigged = 0				// true if rigged to explode

// the smaller bulb light fixture

/obj/light/small
	icon_state = "bulb1"
	base_state = "bulb"
	fitting = "bulb"
	brightness_range = 5
	brightness_power = 3
	light_type = /obj/item/weapon/light/bulb
// the desk lamp
/obj/light/lamp
	name = "desk lamp"
	icon_state = "lamp1"
	base_state = "lamp"
	fitting = "bulb"
	brightness_range = 5
	light_type = /obj/item/weapon/light/bulb
	brightness_color = LIGHT_COLOR_YELLOW
	var/switchon = 0		// independent switching for lamps - not controlled by area lightswitch

// create a new lighting fixture
/obj/light/New()
	..()
	if(!istype(src, /obj/light/lamp))
		pixel_y = 16
		filters = filter(type="drop_shadow", size=1, x=0, y=-30, color="#0000004D")
	spawn(1)	update()

// update the icon_state and luminosity of the light depending on its state
/obj/light/proc/update()

	switch(status)		// set icon_states
		if(LIGHT_OK)
			icon_state = "[base_state][on]"
		if(LIGHT_EMPTY)
			icon_state = "[base_state]-empty"
			on = 0
		if(LIGHT_BURNED)
			icon_state = "[base_state]-burned"
			on = 0
		if(LIGHT_BROKEN)
			icon_state = "[base_state]-broken"
			on = 0

	if(on && (light_range != brightness_range || light_power != brightness_power || light_color != brightness_color))
		set_light(brightness_range, brightness_power, brightness_color)
	else
		set_light(0)


// attempt to set the light's on/off status
// will not switch on if broken/burned/empty
/obj/light/proc/seton(var/s)
	on = (s && status == LIGHT_OK)
	update()

// examine verb
/obj/light/examine()
	if(..())
		var/msg = ""
		switch(status)
			if(LIGHT_OK)		msg = "It's turned o[on? "n" : "ff"]."
			if(LIGHT_EMPTY)		msg = "The [fitting] has been removed."
			if(LIGHT_BURNED)	msg = "The [fitting] is burnt out."
			if(LIGHT_BROKEN)	msg = "The [fitting] has been smashed."
		if(msg)
			usr << "<I>[msg]</I>"
			if(isturf(src.loc))	new/obj/maptexttest(msg, src, 1, can_hear=list(usr))
		return 1

// attack with item - insert light (if right type), otherwise try to break the light
/obj/light/attackby(obj/item/W, mob/user, params)
	// attempt to insert light
	if(istype(W, /obj/item/weapon/light))
		if(status != LIGHT_EMPTY)
			user << "There is a [fitting] already inserted."
			return
		else
			var/obj/item/weapon/light/L = W
			if(istype(L, light_type))
				status = L.status
				user << "You insert the [L.name]."
				switchcount = L.switchcount
				rigged = L.rigged
				del(L)

				on = has_power()
				update()
				user.update_clothing()
			else
				user << "This type of light requires a [fitting]."
				return

		// attempt to break the light

	else if(status != LIGHT_BROKEN && status != LIGHT_EMPTY)
		var/base_prob = 1
		shake_animation(src)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			base_prob += H.get_stat("POW")
			H.approach_animation(src)
		if(prob(base_prob+W.force * 5))
			user.visible_message("[SRED]<I>The <B>[name]</B> has been smashed by [chaticon(user)]</I>![_S]")
			broken()
			playsound(src, 'sound/jbsounds/window_break.ogg', 40)
			return
		weak_shake(src)
		..()

	// attempt to stick weapon into light socket
	else if(status == LIGHT_EMPTY)
		user << "You stick \the [W.name] into the light socket!"
		if(has_power())
			var/datum/effects/system/spark_spread/s = new /datum/effects/system/spark_spread
			s.set_up(3, 1, src)
			s.start()


// returns whether this light has power
// true if area has power and lightswitch is on
/obj/light/proc/has_power()
	var/area/A = src.loc.loc
	return A.master.lightswitch


// attack with hand - remove tube/bulb
// if hands aren't protected and the light is on, burn the player

/obj/light/attack_hand(mob/user)
	if(status == LIGHT_EMPTY)
		user << "There is no [fitting] in this light."
		return

	// make it burn hands if not wearing fire-insulated gloves
	if(!on)
		// create a light tube/bulb item and put it in the user's hand
		var/obj/item/weapon/light/L = new light_type(usr.loc)
		L.status = status
		L.rigged = rigged
		L.switchcount = switchcount
		L.update()
		src.switchcount = 0
		src.status = LIGHT_EMPTY
		src.update()
		L.attack_hand(usr)

// break the light and make sparks if was on

/obj/light/proc/broken()
	if(status == LIGHT_EMPTY)
		return

	if(status == LIGHT_OK || status == LIGHT_BURNED)
		playsound(src.loc, 'sound/effects/Glasshit.ogg', 75, 1)
	if(on)
		var/datum/effects/system/spark_spread/s = new /datum/effects/system/spark_spread
		s.set_up(3, 1, src)
		s.start()
	status = LIGHT_BROKEN
	update()

// special handling for desk lamps
// if attack with hand, only "grab" attacks are an attempt to remove bulb
// otherwise, switch the lamp on/off

/obj/light/lamp/attack_hand(mob/user)

	if(user.a_intent == "grab")
		..()
	else
		switchon = !switchon
		user.approach_animation(src)
		seton(switchon)
		playsound(src.loc, on ? 'sound/jbsounds/desklamp_on.ogg' : 'sound/jbsounds/desklamp_off.ogg', 60)

// returns whether this lamp has power
// true if area has power and lamp switch is on

/obj/light/lamp/has_power()
	return switchon


// the light item
// can be tube or bulb subtypes
/obj/item/weapon/light
	icon = 'icons/obj/lighting.dmi'
	flags = FPRINT | TABLEPASS
	w_class = 2
	var/status = 0		// LIGHT_OK, LIGHT_BURNED or LIGHT_BROKEN
	var/base_state
	var/switchcount = 0	// number of times switched
	var/rigged = 0		// true if rigged to explode

/obj/item/weapon/light/tube
	name = "light tube"
	desc = "A replacement light tube."
	icon_state = "ltube"
	base_state = "ltube"
	item_state = "c_tube"

/obj/item/weapon/light/bulb
	name = "light bulb"
	desc = "A replacement light bulb."
	icon_state = "lbulb"
	base_state = "lbulb"
	item_state = "egg"

// update the icon state and description of the light
/obj/item/weapon/light
	proc/update()
		switch(status)
			if(LIGHT_OK)
				icon_state = base_state
				desc = "A replacement [name]."
			if(LIGHT_BURNED)
				icon_state = "[base_state]-burned"
				desc = "A burnt-out [name]."
			if(LIGHT_BROKEN)
				icon_state = "[base_state]-broken"
				desc = "A broken [name]."


/obj/item/weapon/light/New()
	..()
	update()

// called after an attack with a light item
// shatter light, unless it was an attempt to put it in a light socket
/obj/item/weapon/light/afterattack(atom/target, mob/user)
	if(istype(target, /obj/light))
		return
	if(user.a_intent != "hurt")
		return

	if(status == LIGHT_OK || status == LIGHT_BURNED)
		user << "The [name] shatters!"
		status = LIGHT_BROKEN
		playsound(src.loc, 'sound/effects/Glasshit.ogg', 75, 1)
		update()
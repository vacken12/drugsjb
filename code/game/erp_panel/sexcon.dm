#define SECOND * 10
#define SECONDS * 10
#define MINUTE * 600
#define MINUTES * 600

#define MAX_AROUSAL 150
#define PASSIVE_EJAC_THRESHOLD 100
#define ACTIVE_EJAC_THRESHOLD 100
#define SEX_MAX_CHARGE 300
#define CHARGE_FOR_CLIMAX 100
#define AROUSAL_HARD_ON_THRESHOLD 20
#define CHARGE_RECHARGE_RATE (CHARGE_FOR_CLIMAX / (5 MINUTES))
#define AROUSAL_TIME_TO_UNHORNY (5 SECONDS)
#define SPENT_AROUSAL_RATE (3 / (1 SECONDS))

#define AROUSAL_HIGH_UNHORNY_RATE (1.5 / (1 SECONDS))
#define AROUSAL_MID_UNHORNY_RATE (0.4 / (1 SECONDS))
#define AROUSAL_LOW_UNHORNY_RATE (0.2 / (1 SECONDS))

#define MOAN_COOLDOWN (3 SECONDS)

#define SEX_SPEED_LOW 1
#define SEX_SPEED_MID 2
#define SEX_SPEED_HIGH 3

#define SEX_SPEED_MIN 1
#define SEX_SPEED_MAX 3

#define SEX_FORCE_LOW 1
#define SEX_FORCE_MID 2
#define SEX_FORCE_HIGH 3

#define SEX_FORCE_MIN 1
#define SEX_FORCE_MAX 3

#define SEX_ZONE_GROIN "groin"
#define SEX_ZONE_MOUTH "mouth"
#define SEX_ZONE_CHEST "chest"

#define SEX_FINISH_NONE 0
#define SEX_FINISH_USER 1
#define SEX_FINISH_TARGET 2

#define SEX_ACTION(sex_action_type) sex_actions[sex_action_type]

#define SPAN_STYLE(style, X) "<span style='[style]'>[X]</span>"
#define SPAN_LOVE(X) "<span class='hscene'>[X]</span>"
#define SPAN_NOTICE(X) "<span class='notice'>[X]</span>"
#define SPAN_WARNING(X) "<span class='alert'>[X]</span>"
#define QDELETED(X) (!(X))

var/global/list/sex_actions = null
var/global/list/sex_sounds = null
var/global/list/sex_controllers = list()
/proc/build_sex_actions()
	. = list()
	for(var/path in typesof(/datum/sex_action))
		if(path == /datum/sex_action || !ispath(path))
			continue
		.[path] = new path()
	return .

/// Menu background (animated, transparent gif tiled over white) and divider line. Replace the files to restyle the menu.
#define SEX_UI_BACKGROUND 'code/game/erp_panel/hearts.gif'
#define SEX_UI_DIVIDER 'code/game/erp_panel/divider.png'

/// Sound keys, see sex_sounds in init_sex_globals()
#define SEX_SOUND_INSERT "insert"
#define SEX_SOUND_THRUST "thrust"
#define SEX_SOUND_STROKE "stroke"
#define SEX_SOUND_ORAL "oral"
#define SEX_SOUND_MOAN_LIGHT "moan_light"
#define SEX_SOUND_MOAN_HEAVY "moan_heavy"

/* SOUND STUBS
Put your sound files into these lists, e.g. SEX_SOUND_INSERT = list('sound/your/file1.ogg', 'sound/your/file2.ogg').
An empty list means silence. A random entry of the list is played.
*/
/proc/init_sex_globals()
	if(!sex_actions)
		sex_actions = build_sex_actions()
	if(!sex_sounds)
		sex_sounds = list(\
			SEX_SOUND_INSERT = list('sound/jbsounds/H/fuck2.ogg'),\
			SEX_SOUND_THRUST = list('sound/jbsounds/H/fuck6.ogg'),\
			SEX_SOUND_STROKE = list('sound/jbsounds/H/spank1.ogg'),\
			SEX_SOUND_ORAL = list('sound/jbsounds/H/suck1.ogg', 'sound/jbsounds/H/suck2.ogg'),\
			SEX_SOUND_MOAN_LIGHT = list('sound/jbsounds/H/moan3.ogg'),\
			SEX_SOUND_MOAN_HEAVY = list('sound/jbsounds/H/moan5.ogg'))
	return

/proc/play_sex_sound(atom/source, sound_key, volume = 30)
	var/list/sounds = sex_sounds ? sex_sounds[sound_key] : null
	if(!length(sounds))
		return
	playsound(source, pick(sounds), volume, TRUE, -2)

// ===== Compatibility / helpers =====

/mob
	var/list/sexcon_overlays

/obj/decal/cleanable/jbschool_cum
	name = "cum"
	desc = "Sticky white fluid."
	icon = 'icons/effects/blood.dmi'
	icon_state = "floor1"
	density = 0
	anchored = 1
	layer = 2
	random_icon_states = list("floor1", "floor2", "floor3", "floor4", "floor5", "floor6", "floor7")

/obj/decal/cleanable/jbschool_cum/New()
	..()
	if(random_icon_states && random_icon_states.len)
		icon_state = pick(random_icon_states)

/obj/screen/fullscreen
	icon = 'icons/mob/screen1.dmi'
	icon_state = "black"
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	layer = 15
	mouse_opacity = 0

/obj/screen/fullscreen/horny
	name = "horny"
	color = "#ff4fa0"

/mob/proc/overlay_fullscreen(id, type, severity = 1)
	if(!client)
		return
	if(!sexcon_overlays)
		sexcon_overlays = list()
	var/obj/screen/fullscreen/F = sexcon_overlays[id]
	if(!F || !istype(F, type))
		if(F)
			clear_fullscreen(id, 0)
		F = new type
		F.name = id
		client.screen += F
		sexcon_overlays[id] = F
	F.alpha = Clamp(round(severity * 22), 20, 160)

/mob/proc/clear_fullscreen(id, animated = 0)
	if(!sexcon_overlays)
		return
	var/obj/screen/fullscreen/F = sexcon_overlays[id]
	if(F)
		if(client)
			client.screen -= F
		sexcon_overlays.Remove(id)
		del(F)

/mob/proc/incapacitated()
	return (stat != 0 || paralysis || stunned || weakened > 1)

// ===== Controller =====

/proc/add_cum_floor(turf/T)
	if(!isturf(T))
		return
	new /obj/decal/cleanable/jbschool_cum(T)

/// Logs to the admin attack log. Handles the user == target case.
/proc/sexcon_log(mob/user, mob/target, message)
	if(!user)
		return
	if(target && target != user)
		log_admin("SEX: [key_name(user)] with [key_name(target)]: [message]")
	else
		log_admin("SEX: [key_name(user)]: [message]")

/proc/do_thrust_animate(atom/movable/user, atom/movable/target, pixels = 4, time = 2.7)
	var/oldx = user.pixel_x
	var/oldy = user.pixel_y
	var/target_x = oldx
	var/target_y = oldy
	var/direction = get_dir(user, target)
	if(user.loc == target.loc)
		direction = user.dir
	switch(direction)
		if(NORTH)
			target_y += pixels
		if(SOUTH)
			target_y -= pixels
		if(WEST)
			target_x -= pixels
		if(EAST)
			target_x += pixels

	animate(user, pixel_x = target_x, pixel_y = target_y, time = time)
	animate(user, pixel_x = oldx, pixel_y = oldy, time = time)


/datum/sex_controller
	/// The user and the owner of the controller
	var/mob/living/carbon/human/user
	/// Target of our actions, can be ourself
	var/mob/living/carbon/human/target
	/// Whether the user desires to stop his current action
	var/desire_stop = FALSE
	/// What is the current performed action
	var/current_action = null
	/// Enum of desired speed
	var/speed = SEX_SPEED_MID
	/// Enum of desired force
	var/force = SEX_FORCE_MID
	/// Our arousal
	var/arousal = 0
	/// Our charge gauge
	var/charge = SEX_MAX_CHARGE
	/// Whether we want to screw until finished, or non stop
	var/do_until_finished = TRUE
	var/last_arousal_increase_time = 0
	var/last_ejaculation_time = 0
	var/last_moan = 0
	var/msg_signature = ""
	var/last_msg_signature = 0
	var/last_process_time = 0

/datum/sex_controller/New(mob/living/carbon/human/owner)
	..()
	user = owner
	init_sex_globals()

/datum/sex_controller/Del()
	if(src in sex_controllers)
		sex_controllers -= src
	set_target(null)
	if(user)
		user.clear_fullscreen("horny", 0)
		if(user.sexcon == src)
			user.sexcon = null
	user = null
	return ..()

/datum/sex_controller/proc/start_processing()
	if(!(src in sex_controllers))
		sex_controllers += src

/datum/sex_controller/proc/stop_processing()
	spawn(0)
		if(src)
			sex_controllers -= src

/// Changes the target
/datum/sex_controller/proc/set_target(mob/living/carbon/human/new_target)
	target = new_target

/datum/sex_controller/proc/do_message_signature(sigkey)
	var/properkey = "[speed][force][sigkey]"
	if(properkey == msg_signature && last_msg_signature + 4 SECONDS >= world.time)
		return FALSE
	msg_signature = properkey
	last_msg_signature = world.time
	return TRUE

/datum/sex_controller/proc/is_spent()
	return charge < CHARGE_FOR_CLIMAX

/datum/sex_controller/proc/finished_check()
	if(!do_until_finished)
		return FALSE
	return just_ejaculated()

/datum/sex_controller/proc/just_ejaculated()
	return (last_ejaculation_time + 2 SECONDS >= world.time)

/datum/sex_controller/proc/adjust_speed(amt)
	speed = Clamp(speed + amt, SEX_SPEED_MIN, SEX_SPEED_MAX)

/datum/sex_controller/proc/adjust_force(amt)
	force = Clamp(force + amt, SEX_FORCE_MIN, SEX_FORCE_MAX)

/datum/sex_controller/proc/update_pink_screen()
	if(!user)
		return
	if(arousal > 0)
		user.overlay_fullscreen("horny", /obj/screen/fullscreen/horny, Clamp(1 + round(arousal / 25), 1, 6))
	else
		user.clear_fullscreen("horny")

/// Someone else's controller, or our own, climaxed onto the partner
/datum/sex_controller/proc/cum_onto(mob/living/carbon/human/partner)
	sexcon_log(user, partner, "came onto the target")
	add_cum_floor(get_turf(partner))
	after_ejaculation()

/datum/sex_controller/proc/cum_into(mob/living/carbon/human/partner)
	sexcon_log(user, partner, "came inside the target")
	after_ejaculation()

/datum/sex_controller/proc/ejaculate()
	sexcon_log(user, user, "orgasmed")
	if(user.gender == FEMALE)
		user.visible_message(SPAN_LOVE("[user] tightens in ecstasy!"))
		after_ejaculation()
	else if(user.gender == MALE)
		user.visible_message(SPAN_LOVE("[user] spills on the floor!"))
		add_cum_floor(get_turf(user))
		after_ejaculation()

/datum/sex_controller/proc/after_ejaculation()
	set_arousal(40)
	adjust_charge(-CHARGE_FOR_CLIMAX)
	do_moan(TRUE)
	last_ejaculation_time = world.time

/datum/sex_controller/proc/set_charge(amount)
	var/empty = is_spent()
	charge = Clamp(amount, 0, SEX_MAX_CHARGE)
	var/after_empty = is_spent()
	if(empty && !after_empty)
		user << SPAN_NOTICE("You don't feel so spent anymore.")
	if(!empty && after_empty)
		user << SPAN_NOTICE("You are spent!")
	if(charge < SEX_MAX_CHARGE)
		start_processing()

/datum/sex_controller/proc/adjust_charge(amount)
	set_charge(charge + amount)

/datum/sex_controller/proc/handle_charge(dt)
	adjust_charge(dt * CHARGE_RECHARGE_RATE)
	if(is_spent())
		if(arousal > 60)
			user << SPAN_WARNING("You are too spent!")
			adjust_arousal(-20)
		adjust_arousal(-dt * SPENT_AROUSAL_RATE)

/datum/sex_controller/proc/set_arousal(amount)
	if(amount > arousal)
		last_arousal_increase_time = world.time
	arousal = Clamp(amount, 0, MAX_AROUSAL)
	update_pink_screen()
	if(arousal > 0)
		start_processing()

/datum/sex_controller/proc/adjust_arousal(amount)
	set_arousal(arousal + amount)

/// Applies arousal to action_target. giving = the sender is the one doing the action (affects how strongly force counts)
/datum/sex_controller/proc/perform_sex_action(mob/living/carbon/human/action_target, arousal_amt, giving)
	action_target.get_sexcon().receive_sex_action(arousal_amt, giving, force)

/datum/sex_controller/proc/receive_sex_action(arousal_amt, giving, applied_force)
	arousal_amt *= get_force_pleasure_multiplier(applied_force, giving)

	if(user.stat == 2)
		arousal_amt = 0

	adjust_arousal(arousal_amt)
	try_do_moan(arousal_amt)

/datum/sex_controller/proc/try_do_moan(arousal_amt)
	if(arousal_amt < 1.5)
		return
	if(user.stat != 0)
		return
	if(last_moan + MOAN_COOLDOWN >= world.time)
		return
	if(prob(50))
		return
	do_moan(arousal_amt > 5)

/datum/sex_controller/proc/do_moan(heavy)
	last_moan = world.time
	if(user.stat != 0 || user.is_muzzled())
		return
	play_sex_sound(user, heavy ? SEX_SOUND_MOAN_HEAVY : SEX_SOUND_MOAN_LIGHT, 40)
	user.visible_message(SPAN_LOVE("[user] [heavy ? "moans loudly" : "lets out a soft moan"]."))

/datum/sex_controller/proc/check_active_ejaculation()
	if(arousal < ACTIVE_EJAC_THRESHOLD)
		return FALSE
	if(is_spent())
		return FALSE
	return TRUE

/datum/sex_controller/proc/handle_passive_ejaculation()
	if(arousal < PASSIVE_EJAC_THRESHOLD)
		return
	if(is_spent())
		return
	ejaculate()

/datum/sex_controller/proc/considered_limp()
	return arousal < AROUSAL_HARD_ON_THRESHOLD

/// dt is in deciseconds, all rates are per decisecond
/datum/sex_controller/proc/process()
	if(QDELETED(user))
		stop_processing()
		return
	var/dt = 10
	if(last_process_time)
		dt = Clamp(world.time - last_process_time, 1, 50)
	last_process_time = world.time
	handle_arousal_unhorny(dt)
	handle_charge(dt)
	handle_passive_ejaculation()
	if(arousal <= 0 && charge >= SEX_MAX_CHARGE && !current_action)
		stop_processing()
		return

/datum/sex_controller/proc/handle_arousal_unhorny(dt)
	if(last_arousal_increase_time + AROUSAL_TIME_TO_UNHORNY >= world.time)
		return
	var/rate
	if(arousal < 25)
		rate = AROUSAL_LOW_UNHORNY_RATE
	else if(arousal < 40)
		rate = AROUSAL_MID_UNHORNY_RATE
	else
		rate = AROUSAL_HIGH_UNHORNY_RATE
	adjust_arousal(-dt * rate)

/datum/sex_controller/proc/start(mob/living/carbon/human/new_target)
	if(!ishuman(new_target))
		return
	if(current_action && new_target != target)
		user << SPAN_WARNING("Finish what you are doing first.")
		return
	set_target(new_target)
	if(new_target != user)
		new_target.get_sexcon()
	show_ui()

/datum/sex_controller/proc/show_ui()
	if(QDELETED(user) || QDELETED(target) || !user.client)
		return
	// Makes the images available to the browser window under these names
	user << browse_rsc(SEX_UI_BACKGROUND, "sexcon_hearts.gif")
	user << browse_rsc(SEX_UI_DIVIDER, "sexcon_divider.png")
	var/list/dat = list()
	dat += "<style>body{background:#ffffff url('sexcon_hearts.gif') repeat;margin:8px}</style>"
	dat += "<center><a href='?src=\ref[src];task=speed_down'>&lt;</a> [get_speed_string()] <a href='?src=\ref[src];task=speed_up'>&gt;</a> ~|~ <a href='?src=\ref[src];task=force_down'>&lt;</a> [get_force_string()] <a href='?src=\ref[src];task=force_up'>&gt;</a></center>"
	if(target == user)
		dat += "<center>Doing unto yourself</center>"
	else
		dat += "<center>Doing unto [target]</center>"
	if(current_action)
		dat += "<center><a href='?src=\ref[src];task=stop'>Stop</a></center>"
	else
		dat += "<br>"
	dat += "<div style=\"height:16px;background:url('sexcon_divider.png') repeat-x\"></div>"
	dat += "<table width='100%'><td width='50%'></td><td width='50%'></td><tr>"
	var/i = 0
	for(var/action_type in sex_actions)
		var/datum/sex_action/action = SEX_ACTION(action_type)
		if(!action.shows_on_menu(user, target))
			continue
		dat += "<td><center>"
		if(current_action == action_type)
			dat += "<a href='?src=\ref[src];task=action;action_type=[action_type]' style='font-weight:bold;color:#f05ee1'>[action.name]</a>"
		else if(can_perform_action(action_type))
			dat += "<a href='?src=\ref[src];task=action;action_type=[action_type]'>[action.name]</a>"
		else
			dat += "<span style='color:#777777'>[action.name]</span>"
		dat += "</center></td>"
		i++
		if(i >= 2)
			i = 0
			dat += "</tr><tr>"
	dat += "</tr></table>"
	var/html = ""
	for(var/line in dat)
		html += line
	user << browse(html, "window=sexcon;size=490x550")

/datum/sex_controller/Topic(href, href_list)
	if(usr != user)
		return
	switch(href_list["task"])
		if("action")
			var/action_path = text2path(href_list["action_type"])
			if(!SEX_ACTION(action_path))
				return
			try_start_action(action_path)
		if("stop")
			try_stop_current_action()
		if("speed_up")
			adjust_speed(1)
		if("speed_down")
			adjust_speed(-1)
		if("force_up")
			adjust_force(1)
		if("force_down")
			adjust_force(-1)
	show_ui()

/datum/sex_controller/proc/try_stop_current_action()
	if(!current_action)
		return
	desire_stop = TRUE

/datum/sex_controller/proc/stop_current_action()
	if(!current_action)
		return
	var/datum/sex_action/action = SEX_ACTION(current_action)
	if(!QDELETED(target))
		action.on_finish(user, target)
	desire_stop = FALSE
	current_action = null

/datum/sex_controller/proc/try_start_action(action_type)
	if(action_type == current_action)
		try_stop_current_action()
		return
	if(current_action != null)
		try_stop_current_action()
		return
	if(!action_type)
		return
	if(!can_perform_action(action_type))
		return
	desire_stop = FALSE
	current_action = action_type
	var/datum/sex_action/action = SEX_ACTION(current_action)
	sexcon_log(user, target, "Started sex action: [action.name]")
	start_processing()
	sex_action_loop()

/datum/sex_controller/proc/sex_action_loop()
	set waitfor = FALSE
	var/performed_action_type = current_action
	var/datum/sex_action/action = SEX_ACTION(current_action)
	action.on_start(user, target)
	while(TRUE)
		if(QDELETED(user) || QDELETED(target))
			break
		if(!wait_for_beat(action.do_time / get_speed_multiplier()))
			break
		if(current_action == null || performed_action_type != current_action)
			break
		if(!can_perform_action(current_action))
			break
		if(action.is_finished(user, target))
			break
		if(desire_stop)
			break
		action.on_perform(user, target)
		// It could want to finish afterwards the performed action
		if(action.is_finished(user, target))
			break
		if(!action.continous)
			break
	stop_current_action()

/// Waits for the delay in short slices, so that stopping is responsive
/datum/sex_controller/proc/wait_for_beat(delay)
	var/waited = 0
	while(waited < delay)
		var/slice = min(5, delay - waited)
		sleep(max(1, round(slice)))
		waited += slice
		if(QDELETED(user) || QDELETED(target))
			return FALSE
		if(desire_stop)
			return FALSE
		if(!can_perform_action(current_action))
			return FALSE
	return TRUE

/datum/sex_controller/proc/can_perform_action(action_type)
	if(!action_type)
		return FALSE
	var/datum/sex_action/action = SEX_ACTION(action_type)
	if(!action)
		return FALSE
	if(!inherent_perform_check(action))
		return FALSE
	if(!action.can_perform(user, target))
		return FALSE
	return TRUE

/datum/sex_controller/proc/inherent_perform_check(datum/sex_action/action)
	if(QDELETED(user) || QDELETED(target))
		return FALSE
	if(user != target && get_dist(user, target) > 1)
		return FALSE
	if(action.check_incapacitated && user.incapacitated())
		return FALSE
	if(action.check_same_tile && user != target)
		var/same_tile = (get_turf(user) == get_turf(target))
		var/grab_bypass = (action.aggro_grab_instead_same_tile && user.has_aggressive_grab_on(target))
		if(!same_tile && !grab_bypass)
			return FALSE
	return TRUE

/datum/sex_controller/proc/get_speed_multiplier()
	switch(speed)
		if(SEX_SPEED_LOW)
			return 1.0
		if(SEX_SPEED_MID)
			return 1.5
		if(SEX_SPEED_HIGH)
			return 2.0

/datum/sex_controller/proc/get_force_pleasure_multiplier(passed_force, giving)
	switch(passed_force)
		if(SEX_FORCE_LOW)
			return giving ? 0.8 : 0.6
		if(SEX_FORCE_MID)
			return giving ? 1.0 : 0.8
		if(SEX_FORCE_HIGH)
			return giving ? 1.2 : 1.0

/datum/sex_controller/proc/get_force_string()
	switch(force)
		if(SEX_FORCE_LOW)
			return "<font color='#eac8de'>GENTLE</font>"
		if(SEX_FORCE_MID)
			return "<font color='#e9a8d1'>FIRM</font>"
		if(SEX_FORCE_HIGH)
			return "<font color='#f05ee1'>ROUGH</font>"

/datum/sex_controller/proc/get_speed_string()
	switch(speed)
		if(SEX_SPEED_LOW)
			return "<font color='#eac8de'>SLOW</font>"
		if(SEX_SPEED_MID)
			return "<font color='#e9a8d1'>STEADY</font>"
		if(SEX_SPEED_HIGH)
			return "<font color='#f05ee1'>QUICK</font>"

/datum/sex_controller/proc/get_generic_force_adjective()
	switch(force)
		if(SEX_FORCE_LOW)
			return pick(list("gently", "carefully", "tenderly", "gingerly", "delicately", "lazily"))
		if(SEX_FORCE_MID)
			return pick(list("firmly", "vigorously", "eagerly", "steadily", "intently"))
		if(SEX_FORCE_HIGH)
			return pick(list("roughly", "carelessly", "forcefully", "fervently", "fiercely"))

/datum/sex_controller/proc/spanify_force(string)
	switch(force)
		if(SEX_FORCE_LOW)
			return SPAN_STYLE("color:#eac8de", string)
		if(SEX_FORCE_MID)
			return SPAN_STYLE("color:#e9a8d1", string)
		if(SEX_FORCE_HIGH)
			return SPAN_STYLE("color:#f05ee1;font-weight:bold", string)

// ===== Action base type =====

/// Base type for everything in the sex menu.
/// Most actions only need to set the "requirements" vars and override on_start / on_perform / on_finish.
/datum/sex_action
	var/name = "action"
	/// Time between each on_perform call (before speed multiplier)
	var/do_time = 3.3 SECONDS
	/// Whether the action repeats until stopped
	var/continous = TRUE
	/// Whether user and target must stand on the same tile
	var/check_same_tile = TRUE
	/// An aggressive grab on the target replaces the same tile requirement
	var/aggro_grab_instead_same_tile = TRUE
	var/check_incapacitated = TRUE
	/// TRUE = only usable on yourself, FALSE = only usable on others
	var/self_action = FALSE
	/// Required body gender (MALE / FEMALE) of the user / target. null = any
	var/user_gender
	var/target_gender
	/// SEX_ZONE_* lists that must be uncovered on the user / target
	var/list/user_zones
	var/list/target_zones
	/// SEX_FINISH_* : whose climax ends the action
	var/finish_on = SEX_FINISH_NONE

/datum/sex_action/proc/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(self_action != (user == target))
		return FALSE
	if(user_gender && user.gender != user_gender)
		return FALSE
	if(target_gender && target.gender != target_gender)
		return FALSE
	return TRUE

/datum/sex_action/proc/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!shows_on_menu(user, target))
		return FALSE
	for(var/zone in user_zones)
		if(!user.sex_zone_accessible(zone))
			return FALSE
	for(var/zone in target_zones)
		if(!target.sex_zone_accessible(zone))
			return FALSE
	return TRUE

/datum/sex_action/proc/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return

/datum/sex_action/proc/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return

/datum/sex_action/proc/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return

/datum/sex_action/proc/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target)
	switch(finish_on)
		if(SEX_FINISH_USER)
			return user.get_sexcon().finished_check()
		if(SEX_FINISH_TARGET)
			return target.get_sexcon().finished_check()
	return FALSE

/// Shows the repeating flavour message, unless the same one was just shown
/datum/sex_action/proc/perform_message(mob/living/carbon/human/user, message)
	if(user.sexcon.do_message_signature("[type]"))
		user.visible_message(user.sexcon.spanify_force(message))

// ===== Human glue =====

/mob/living/carbon/human
	var/datum/sex_controller/sexcon

/// Creates the sex controller on first use
/mob/living/carbon/human/proc/get_sexcon() as /datum/sex_controller
	if(!sexcon)
		sexcon = new /datum/sex_controller(src)
	return sexcon

/// Whether this mob may take part in sex actions at all.
/// Put the OOC toggle / consent check here (return FALSE to disable the mechanic for this mob).
/mob/living/carbon/human/proc/can_do_sex()
	return (gender == MALE || gender == FEMALE)

/// Grab intent + shift + dragging yourself onto a human (or onto yourself) opens the sex menu
/// In this codebase MouseDrop is called on the target atom and over_atom is the dragged mob.
/mob/living/carbon/human/MouseDrop(atom/over_atom, atom/source_loc, atom/over_loc, source_control, over_control, mouse_params)
	var/mob/living/carbon/human/dragger
	if(ishuman(over_atom) && over_atom == usr)
		dragger = usr
	if(dragger && dragger.a_intent == "grab" && dragger.can_do_sex())
		var/list/pa = istext(mouse_params) ? params2list(mouse_params) : mouse_params
		if(islist(pa) && ("shift" in pa))
			if(dragger == src || get_dist(dragger, src) <= 1)
				if(dragger != src && !src.can_do_sex())
					return ..()
				dragger.get_sexcon()
				if(dragger != src)
					src.get_sexcon()
				dragger.get_sexcon().start(src)
				return
	return ..()

/// TRUE if this mob holds an aggressive (or stronger) grab on victim
/mob/living/carbon/human/proc/has_aggressive_grab_on(mob/living/carbon/human/victim)
	for(var/obj/item/weapon/grab/G in victim.grabbed_by)
		if(G.assailant == src && G.state >= 2)
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/is_muzzled()
	return istype(wear_mask, /obj/item/weapon/handcuffs/tape)

/// Whether clothing leaves the given SEX_ZONE_* uncovered
/mob/living/carbon/human/proc/sex_zone_accessible(zone)
	return !is_covered(zone)

// ===== Actions =====

/datum/sex_action/cunnilingus
	name = "oral service"
	target_gender = FEMALE
	user_zones = list(SEX_ZONE_MOUTH)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/cunnilingus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to go down on [target]."))

/datum/sex_action/cunnilingus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_ORAL)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures [target] with their mouth.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(target, 2, TRUE)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(SPAN_LOVE("[target] tightens in ecstasy!"))
		target.sexcon.cum_into(user)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/cunnilingus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring [target] with their mouth."))

/datum/sex_action/blowjob
	name = "oral service"
	target_gender = MALE
	user_zones = list(SEX_ZONE_MOUTH)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/blowjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to go down on [target]."))

/datum/sex_action/blowjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_ORAL)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures [target] with their mouth.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(target, 2, TRUE)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(SPAN_LOVE("[target] tightens in pleasure!"))
		target.sexcon.cum_into(user)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/blowjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring [target] with their mouth."))

/datum/sex_action/rimming
	name = "oral service (anal)"
	user_zones = list(SEX_ZONE_MOUTH)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/rimming/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to lick [target]'s rear."))

/datum/sex_action/rimming/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_ORAL)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] licks [target]'s rear.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(target, 2, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/rimming/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops licking [target]'s rear."))

/datum/sex_action/vaginal_sex
	name = "penetrate (vaginal)"
	user_gender = MALE
	target_gender = FEMALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/vaginal_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_INSERT, 20)
	user.visible_message(SPAN_WARNING("[user] enters [target]."))

/datum/sex_action/vaginal_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] thrusts into [target].")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 2, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(SPAN_LOVE("[user] tightens in ecstasy!"))
		user.sexcon.cum_into(target)
	if(user.sexcon.considered_limp())
		user.sexcon.perform_sex_action(target, 1.2, FALSE)
	else
		user.sexcon.perform_sex_action(target, 2.4, FALSE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/vaginal_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] pulls out of [target]."))

/datum/sex_action/vaginal_ride_sex
	name = "ride (vaginal)"
	aggro_grab_instead_same_tile = FALSE
	user_gender = FEMALE
	target_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/vaginal_ride_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_INSERT, 20)
	user.visible_message(SPAN_WARNING("[user] starts to ride [target]."))

/datum/sex_action/vaginal_ride_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] rides [target].")
	do_thrust_animate(user, target)
	if(target.sexcon.considered_limp())
		user.sexcon.perform_sex_action(user, 1.2, TRUE)
	else
		user.sexcon.perform_sex_action(user, 2.4, TRUE)
	user.sexcon.handle_passive_ejaculation()
	user.sexcon.perform_sex_action(target, 2, FALSE)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(SPAN_LOVE("[target] tightens in ecstasy!"))
		target.sexcon.cum_into(user)

/datum/sex_action/vaginal_ride_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] gets off [target]."))

/datum/sex_action/anal_sex
	name = "penetrate (anal)"
	user_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/anal_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_INSERT, 20)
	user.visible_message(SPAN_WARNING("[user] enters [target] from behind."))

/datum/sex_action/anal_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] thrusts into [target] from behind.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 2, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(SPAN_LOVE("[user] tightens in ecstasy!"))
		user.sexcon.cum_into(target)
	if(user.sexcon.considered_limp())
		user.sexcon.perform_sex_action(target, 1.2, FALSE)
	else
		user.sexcon.perform_sex_action(target, 2.4, FALSE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/anal_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] pulls out of [target]."))

/datum/sex_action/anal_ride_sex
	name = "ride (anal)"
	aggro_grab_instead_same_tile = FALSE
	target_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/anal_ride_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_INSERT, 20)
	user.visible_message(SPAN_WARNING("[user] starts to ride [target] from behind."))

/datum/sex_action/anal_ride_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] rides [target].")
	do_thrust_animate(user, target)
	if(target.sexcon.considered_limp())
		user.sexcon.perform_sex_action(target, 1.2, TRUE)
	else
		user.sexcon.perform_sex_action(target, 2.4, TRUE)
	user.sexcon.handle_passive_ejaculation()
	user.sexcon.perform_sex_action(target, 2, FALSE)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(SPAN_LOVE("[target] tightens in ecstasy!"))
		target.sexcon.cum_into(user)

/datum/sex_action/anal_ride_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] gets off [target]."))

/datum/sex_action/throat_sex
	name = "use their mouth"
	user_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_MOUTH)
	finish_on = SEX_FINISH_USER

/datum/sex_action/throat_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_INSERT, 20)
	user.visible_message(SPAN_WARNING("[user] pushes into [target]'s mouth."))

/datum/sex_action/throat_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] thrusts into [target]'s mouth.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 2, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(SPAN_LOVE("[user] tightens in pleasure!"))
		user.sexcon.cum_into(target)
	user.sexcon.perform_sex_action(target, 0, FALSE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/throat_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] pulls out of [target]'s mouth."))

/datum/sex_action/facesitting
	name = "sit on face"
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_MOUTH)
	finish_on = SEX_FINISH_USER

/datum/sex_action/facesitting/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!..())
		return FALSE
	// The user must be standing and the target lying down
	return !user.lying && target.lying

/datum/sex_action/facesitting/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] sits on [target]'s face."))

/datum/sex_action/facesitting/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] grinds on [target]'s face.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 1, TRUE)
	user.sexcon.handle_passive_ejaculation()
	user.sexcon.perform_sex_action(target, 0, FALSE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/facesitting/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] gets off [target]'s face."))

/datum/sex_action/frotting
	name = "rub against"
	user_gender = MALE
	target_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)

/datum/sex_action/frotting/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to rub against [target]."))

/datum/sex_action/frotting/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] rubs against [target].")
	user.sexcon.perform_sex_action(user, 1, TRUE)
	user.sexcon.handle_passive_ejaculation()
	user.sexcon.perform_sex_action(target, 1, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/frotting/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] pulls away from [target]."))

/datum/sex_action/scissoring
	name = "rub against"
	user_gender = FEMALE
	target_gender = FEMALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_GROIN)

/datum/sex_action/scissoring/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] presses against [target]."))

/datum/sex_action/scissoring/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] rubs against [target].")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 1, TRUE)
	user.sexcon.handle_passive_ejaculation()
	user.sexcon.perform_sex_action(target, 1, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/scissoring/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops rubbing against [target]."))

/datum/sex_action/thighjob
	name = "use their thighs"
	user_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)

/datum/sex_action/thighjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] slides between [target]'s thighs."))

/datum/sex_action/thighjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_THRUST)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] uses [target]'s thighs.")
	do_thrust_animate(user, target)
	user.sexcon.perform_sex_action(user, 2, TRUE)
	user.sexcon.handle_passive_ejaculation()

/datum/sex_action/thighjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] slides out from between [target]'s thighs."))

/datum/sex_action/force_thighjob
	name = "use own thighs"
	target_gender = MALE
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/force_thighjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] envelops [target] with their thighs."))

/datum/sex_action/force_thighjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] squeezes [target] with their thighs.")
	do_thrust_animate(target, user)
	user.sexcon.perform_sex_action(target, 2, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/force_thighjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops squeezing [target] with their thighs."))

/datum/sex_action/titjob
	name = "use their chest"
	user_gender = MALE
	target_gender = FEMALE
	user_zones = list(SEX_ZONE_GROIN)
	target_zones = list(SEX_ZONE_CHEST)

/datum/sex_action/titjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] slides between [target]'s breasts."))

/datum/sex_action/titjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] thrusts between [target]'s breasts.")
	user.sexcon.perform_sex_action(user, 2, TRUE)
	user.sexcon.handle_passive_ejaculation()

/datum/sex_action/titjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] slides out from between [target]'s breasts."))

/// Self
/datum/sex_action/masturbate_vagina
	name = "pleasure self"
	self_action = TRUE
	user_gender = FEMALE
	user_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/masturbate_vagina/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts pleasuring themselves."))

/datum/sex_action/masturbate_vagina/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures themselves.")
	user.sexcon.perform_sex_action(user, 2, TRUE)
	user.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_vagina/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring themselves."))

/datum/sex_action/masturbate_penis
	name = "pleasure self"
	self_action = TRUE
	user_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/masturbate_penis/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts pleasuring themselves."))

/datum/sex_action/masturbate_penis/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures themselves.")
	user.sexcon.perform_sex_action(user, 2, TRUE)
	user.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_penis/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring themselves."))

/datum/sex_action/masturbate_anus
	name = "pleasure self (anal)"
	self_action = TRUE
	user_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/masturbate_anus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts pleasuring themselves."))

/datum/sex_action/masturbate_anus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures themselves.")
	user.sexcon.perform_sex_action(user, 2, TRUE)
	user.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_anus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring themselves."))

/// Over someone
/datum/sex_action/masturbate_penis_over
	name = "pleasure self over them"
	check_same_tile = FALSE
	user_gender = MALE
	user_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_USER

/datum/sex_action/masturbate_penis_over/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts pleasuring themselves over [target]..."))

/datum/sex_action/masturbate_penis_over/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] pleasures themselves over [target].")
	user.sexcon.perform_sex_action(user, 2, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(SPAN_LOVE("[user] paints [target]'s body!"))
		user.sexcon.cum_onto(target)

/datum/sex_action/masturbate_penis_over/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops pleasuring themselves."))

/// On someone else
/datum/sex_action/masturbate_other_vagina
	name = "stimulate them"
	check_same_tile = FALSE
	target_gender = FEMALE
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/masturbate_other_vagina/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to stimulate [target]."))

/datum/sex_action/masturbate_other_vagina/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] strokes [target].")
	user.sexcon.perform_sex_action(target, 2, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_other_vagina/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops stimulating [target]."))

/datum/sex_action/masturbate_penis_other
	name = "stimulate them"
	check_same_tile = FALSE
	target_gender = MALE
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/masturbate_penis_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to stimulate [target]."))

/datum/sex_action/masturbate_penis_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] strokes [target].")
	user.sexcon.perform_sex_action(target, 2, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_penis_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops stimulating [target]."))

/datum/sex_action/masturbate_other_anus
	name = "stimulate them (anal)"
	check_same_tile = FALSE
	target_zones = list(SEX_ZONE_GROIN)
	finish_on = SEX_FINISH_TARGET

/datum/sex_action/masturbate_other_anus/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] starts to rub [target]'s rear."))

/datum/sex_action/masturbate_other_anus/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	play_sex_sound(user, SEX_SOUND_STROKE)
	perform_message(user, "[user] [user.sexcon.get_generic_force_adjective()] rubs [target]'s rear.")
	user.sexcon.perform_sex_action(target, 2, TRUE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/masturbate_other_anus/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(SPAN_WARNING("[user] stops rubbing [target]'s rear."))

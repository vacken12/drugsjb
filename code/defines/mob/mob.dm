/mob
	density = 1
	layer = 4.0
	animate_movement = 2
	var/datum/mind/mind

	var/obj/screen/flash = null
	var/obj/screen/pain  = null
	var/obj/screen/blind = null
	var/obj/screen/hands = null
	var/obj/screen/rest = null
	var/obj/screen/pullin = null
	var/obj/screen/sleep_icon = null
	var/obj/screen/throw_icon = null

	var/obj/screen/eye_icon = null
	var/obj/screen/hp_bar = null
	var/obj/screen/sta_bar = null
	var/obj/screen/mood_icon = null
	var/obj/screen/fight_icon = null

	var/obj/screen/hands_selecting_icon = null
	var/obj/screen/zone_sel/zone_sel = null

	var/last_special = 0
	var/computer_id = null
	var/lastattacker = null
	var/lastattacked = null
	var/obj/machinery/machine = null
	var/other_mobs = null
	var/memory = ""
	var/sdisabilities = 0
	var/disabilities = 0
	var/atom/movable/pulling = null
	var/stat = 0.0
	var/next_move = null
	var/prev_move = null
	var/monkeyizing = null
	var/hand = 0.0
	var/eye_blind = 0.0
	var/eye_blurry = 0.0
	var/stuttering = null
	var/real_name = null
	var/blinded = 0
	var/druggy = 0
	var/confused = 0
	var/sleeping = 0.0
	var/resting = 0.0
	var/lying = 0.0
	var/canmove = 1.0
	var/stair_d = 0.0
	var/oxyloss = 0.0
	var/toxloss = 0.0
	var/fireloss = 0.0
	var/timeofdeath = 0.0
	var/bruteloss = 0.0
	var/health = 100
	var/bodytemperature = 310.055	//98.7 F
	var/drowsyness = 0.0
	var/dizziness = 0
	var/is_dizzy = 0
	var/is_jittery = 0
	var/jitteriness = 0
	var/paralysis = 0.0
	var/stunned = 0.0
	var/weakened = 0.0
	var/muted = null
	var/a_intent = "help"
	var/m_intent = "walk"
	var/lastDblClick = 0
	var/lastKnownIP = null
	var/obj/stool/buckled = null
	var/obj/item/weapon/handcuffs/handcuffed = null
	var/obj/item/l_hand = null
	var/obj/item/r_hand = null
	var/obj/item/weapon/back = null
	var/obj/item/weapon/storage/s_active = null
	var/obj/item/clothing/mask/wear_mask = null
	var/r_epil = 0

	var/obj/hud/hud_used = null

	var/list/organs = list(  )
	var/list/organs_bleeding = list(  )
	var/list/organs_written  = list(  )
	var/list/grabbed_by = list(  )

	var/list/mapobjs = list()

	var/in_throw_mode = 0

	var/turf/listed_turf = null //ALT CLICK
	var/music_lastplayed = 0.0	//FOR AO ONI MODE
	var/has_progbar = 0.0		//JB
	var/flammable = 0.0
	var/on_fire = 0.0

	var/mutations = 0
	//telekinesis = 1
	//firemut = 2
	//xray = 4
	//hulk = 8
	//clumsy = 16
	//thermal = 32
	//husk = 64

	var/list/resistances = list()
	var/datum/disease/virus = null

	mouse_drag_pointer = MOUSE_ACTIVE_POINTER

	var/list/absorbed_dna = list()
	var/list/absorbed_minds = list()
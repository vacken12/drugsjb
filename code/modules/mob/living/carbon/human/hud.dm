#define HOVER_COLOR_LIGHT "#7F7F7F"

/obj/hud/proc/human_hud()

	src.adding = list(  )
	src.other = list(  )
	src.vimpaired = list(  )
	src.darkMask = list(  )


	src.g_dither = new src.h_type( src )
	src.g_dither.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.g_dither.name = "Mask"
	src.g_dither.icon_state = "thump"
	src.g_dither.layer = 18
	src.g_dither.mouse_opacity = 0

	src.alien_view = new src.h_type(src)
	src.alien_view.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.alien_view.name = "Thermal"
	src.alien_view.icon_state = "thermal"
	src.alien_view.layer = 18
	src.alien_view.mouse_opacity = 0

	src.blurry = new src.h_type( src )
	src.blurry.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.blurry.name = "Blurry"
	src.blurry.icon_state = "blurry"
	src.blurry.layer = 17
	src.blurry.mouse_opacity = 0

	src.druggy = new src.h_type( src )
	src.druggy.screen_loc = "WEST,SOUTH to EAST,NORTH"
	src.druggy.name = "Druggy"
	src.druggy.icon_state = "druggy"
	src.druggy.layer = 17
	src.druggy.mouse_opacity = 0

	var/obj/screen/using

	using = new src.h_type( src )
	using.name = "Action Intent"
	using.dir = SOUTHWEST
	using.icon_state = (mymob.a_intent == "hurt" ? "harm" : mymob.a_intent)
	using.screen_loc = ui_acti
	using.layer = 20
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using
	action_intent = using

	using = new src.h_type( src )
	using.name = "Movement Speed"
	using.dir = SOUTHWEST
	using.icon_state = (mymob.m_intent == "run" ? "running" : "walking")
	using.screen_loc = ui_movi
	using.layer = 20
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using
	move_intent = using

//Left hud bar

	using = new src.h_type(src)
	using.name = ""
	using.icon_state = "hud1"
	using.screen_loc = "NORTH,-2 to NORTH-5,-2"
	using.overlays += icon('icons/mob/screen1.dmi',"border1")
	using.layer = 19
	src.adding += using

	using = new src.h_type(src)
	using.name = ""
	using.icon_state = "hud2"
	using.screen_loc = "NORTH,-1 to NORTH-5,-1"
	using.layer = 19
	src.adding += using

	using = new src.h_type(src)
	using.name = ""
	using.icon_state = "hud3"
	using.screen_loc = "NORTH,0 to NORTH-5,0"
	using.overlays += icon('icons/mob/screen1.dmi',"border3")
	using.layer = 19
	src.adding += using

	using = new src.h_type(src)
	using.name = ""
	using.screen_loc = "NORTH,-2"
	using.overlays += icon('icons/mob/screen1bar.dmi',"border2")
	using.layer = 19.01
	src.adding += using

	using = new src.h_type( src )
	using.name = "JB HIGH: 蒸発 美人"
	using.icon = 'icons/mob/screen1logo.dmi'
	using.icon_state = "logotype"
	using.screen_loc = ui_logo
	using.layer = 20
	src.adding += using


//Right hud bar
	using = new src.h_type(src)
	using.name = ""
	using.icon_state = "hud4"
	using.screen_loc = "EAST+1,SOUTH to EAST+1,NORTH"
	using.layer = 19
	src.adding += using

	using = new src.h_type( src )
	using.name = "Drop Held Item"
	using.icon_state = "act_drop"
	using.screen_loc = ui_dropbutton
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new src.h_type( src )
	using.name = "Uniform"
	using.dir = SOUTH
	using.icon_state = "center"
	using.screen_loc = ui_twear
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Jacket"
	using.dir = SOUTH
	using.icon_state = "equip"
	using.screen_loc = ui_suit
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Holding (Right)"
	using.dir = WEST
	using.icon_state = "equip"
	using.screen_loc = ui_rhand
	using.layer = 19
	src.adding += using

	using = new src.h_type( src )
	using.name = "Holding (Left)"
	using.dir = EAST
	using.icon_state = "equip"
	using.screen_loc = ui_lhand
	using.layer = 19
	src.adding += using

	using = new src.h_type( src )
	using.name = "Phone"
	using.dir = SOUTHWEST
	using.icon_state = "equip"
	using.screen_loc = ui_id
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new src.h_type( src )
	using.name = "Face"
	using.dir = NORTH
	using.icon_state = "equip"
	using.screen_loc = ui_mask
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Back"
	using.dir = NORTHEAST
	using.icon_state = "equip"
	using.screen_loc = ui_back
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Left Pocket"
	using.icon_state = "pocket"
	using.screen_loc = ui_lpock
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new src.h_type( src )
	using.name = "Right Pocket"
	using.icon_state = "pocket"
	using.screen_loc = ui_rpock
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new src.h_type( src )
	using.name = "Resist"
	using.icon_state = "act_resist"
	using.screen_loc = ui_resist
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new src.h_type( src )
	using.name = "Wallet"
	using.icon_state = "wallet"
	using.screen_loc = ui_wallet
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Eyewear"
	using.icon_state = "glasses"
	using.screen_loc = ui_glasses
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Ears"
	using.icon_state = "ears"
	using.screen_loc = ui_ears
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Hat"
	using.icon_state = "hair"
	using.screen_loc = ui_head
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Left Glove"
	using.icon_state = "l_glove"
	using.screen_loc = ui_lglov
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Neckwear"
	using.icon_state = "neck"
	using.screen_loc = ui_neck
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Right Glove"
	using.icon_state = "r_glove"
	using.screen_loc = ui_rglov
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Left Sock"
	using.icon_state = "l_sock"
	using.screen_loc = ui_lsock
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Bottomwear"
	using.icon_state = "trousers"
	using.screen_loc = ui_bwear
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Right Sock"
	using.icon_state = "r_sock"
	using.screen_loc = ui_rsock
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Left Shoe"
	using.icon_state = "l_shoe"
	using.screen_loc = ui_lshoe
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Underwear"
	using.icon_state = "underwear"
	using.screen_loc = ui_uwear
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Right Shoe"
	using.icon_state = "r_shoe"
	using.screen_loc = ui_rshoe
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = "Belt"
	using.icon_state = "belt"
	using.screen_loc = ui_belt
	using.layer = 19
	using.hover_color = HOVER_COLOR_LIGHT
	src.other += using

	using = new src.h_type( src )
	using.name = null
	using.icon_state = "dither50"
	using.screen_loc = "1,1 to 5,15"
	using.layer = 17
	using.mouse_opacity = 0
	src.vimpaired += using

	using = new src.h_type( src )
	using.name = null
	using.icon_state = "dither50"
	using.screen_loc = "5,1 to 10,5"
	using.layer = 17
	using.mouse_opacity = 0
	src.vimpaired += using

	using = new src.h_type( src )
	using.name = null
	using.icon_state = "dither50"
	using.screen_loc = "6,11 to 10,15"
	using.layer = 17
	using.mouse_opacity = 0
	src.vimpaired += using

	using = new src.h_type( src )
	using.name = null
	using.icon_state = "dither50"
	using.screen_loc = "11,1 to 15,15"
	using.layer = 17
	using.mouse_opacity = 0
	src.vimpaired += using

	mymob.hands_selecting_icon = new /obj/screen(null)
	mymob.hands_selecting_icon.icon_state = "selecting"
	mymob.hands_selecting_icon.name = ""
	mymob.hands_selecting_icon.mouse_opacity = 0
	mymob.hands_selecting_icon.screen_loc = ui_rhand

	mymob.hp_bar = new /obj/screen(null)
	mymob.hp_bar.icon = 'icons/mob/screen1bar.dmi'
	mymob.hp_bar.icon_state = "hp20"
	mymob.hp_bar.name = "Health"
	mymob.hp_bar.screen_loc = ui_bars
	var/image/I = image('icons/mob/screen1bar.dmi',icon_state="HPBAR")
	I.appearance_flags = RESET_COLOR
	mymob.hp_bar.overlays += I
	mymob.hp_bar.underlays+= icon('icons/mob/screen1bar.dmi',"HPUNDERLAY")

	mymob.sta_bar = new /obj/screen(null)
	mymob.sta_bar.icon = 'icons/mob/screen1bar.dmi'
	mymob.sta_bar.icon_state = "sta20"
	mymob.sta_bar.name = "Stamina"
	mymob.sta_bar.screen_loc = ui_bars2
	mymob.sta_bar.overlays += icon('icons/mob/screen1bar.dmi',"STABAR")
	mymob.sta_bar.underlays+= icon('icons/mob/screen1bar.dmi',"STAUNDERLAY")

	using = new src.h_type( src )
	using.name = "Nurse-Chan's Check-up"
	using.icon = 'icons/mob/screen1nurse.dmi'
	using.icon_state = "nurse"
	using.screen_loc = ui_nurse
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	using = new /obj/screen(null)
	using.icon_state = "notes"
	using.name = "Memories"
	using.screen_loc = ui_notes
	using.hover_color = HOVER_COLOR_LIGHT
	src.adding += using

	mymob.eye_icon = new /obj/screen(null)
	mymob.eye_icon.icon_state = "eye_open"
	mymob.eye_icon.name = "Close Eyes"
	mymob.eye_icon.screen_loc = ui_eye
	mymob.eye_icon.hover_color = HOVER_COLOR_LIGHT

	mymob.mood_icon = new /obj/screen(null)
	mymob.mood_icon.icon_state = "mood_Neutral"
	mymob.mood_icon.name = "My Mood"
	mymob.mood_icon.screen_loc = ui_health
	mymob.mood_icon.hover_color = HOVER_COLOR_LIGHT

	mymob.fight_icon = new /obj/screen(null)
	mymob.fight_icon.name = "Fight"
	mymob.fight_icon.icon_state = "fight0"
	mymob.fight_icon.screen_loc = ui_fight
	mymob.fight_icon.hover_color = HOVER_COLOR_LIGHT

	mymob.throw_icon = new /obj/screen(null)
	mymob.throw_icon.icon_state = "act_throw_off"
	mymob.throw_icon.name = "Throw Held Item"
	mymob.throw_icon.screen_loc = ui_throw
	mymob.throw_icon.hover_color = HOVER_COLOR_LIGHT

	mymob.pullin = new /obj/screen( null )
	mymob.pullin.icon_state = "pull0"
	mymob.pullin.name = "Pulling"
	mymob.pullin.screen_loc = ui_pull
	mymob.pullin.hover_color = HOVER_COLOR_LIGHT

	mymob.pain = new /obj/screen( null )
	mymob.pain.screen_loc = "1,1 to 15,15"
	mymob.pain.mouse_opacity = 0
	mymob.pain.icon_state = "blank"
	mymob.pain.name = "pain"

	mymob.blind = new /obj/screen( null )
	mymob.blind.name = "black"
	mymob.blind.mouse_opacity = 0
	mymob.blind.screen_loc = "1,1 to 15,15"

	mymob.flash = new /obj/screen( null )
	mymob.flash.icon_state = "blank"
	mymob.flash.name = "flash"
	mymob.flash.mouse_opacity = 0
	mymob.flash.screen_loc = "1,1 to 15,15"
	mymob.flash.layer = 17

	mymob.hands = new /obj/screen( null )
	mymob.hands.icon_state = "hand"
	mymob.hands.name = "Swap Hands"
	mymob.hands.screen_loc = ui_hand
	mymob.hands.dir = NORTH
	mymob.hands.hover_color = HOVER_COLOR_LIGHT

	mymob.sleep_icon = new /obj/screen( null )
	mymob.sleep_icon.icon_state = "sleep0"
	mymob.sleep_icon.name = "Beauty Sleep"
	mymob.sleep_icon.screen_loc = ui_sleep
	mymob.sleep_icon.hover_color = HOVER_COLOR_LIGHT

	mymob.rest = new /obj/screen( null )
	mymob.rest.icon_state = "rest0"
	mymob.rest.name = "Rest"
	mymob.rest.screen_loc = ui_rest
	mymob.rest.hover_color = HOVER_COLOR_LIGHT

	mymob.zone_sel = new /obj/screen/zone_sel( null )
	mymob.zone_sel.icon_state = (mymob.gender == MALE) ? "M" : "F"
	mymob.zone_sel.overlays = null
	mymob.zone_sel.overlays += image("icon" = 'icons/mob/screen1zonesel.dmi', "icon_state" = "[mymob.zone_sel.selecting][mymob.zone_sel.icon_state]")

	mymob.fov = new /obj/screen/fov()

	mymob.client.screen = null

	mymob.client.screen += list(mymob.fov, mymob.hands_selecting_icon, mymob.mood_icon, mymob.hp_bar, mymob.sta_bar, mymob.eye_icon, \
	mymob.throw_icon, mymob.zone_sel, mymob.hands, mymob.pullin, mymob.pain, mymob.blind, mymob.flash, mymob.rest, mymob.sleep_icon, \
	mymob.fight_icon)

	mymob.client.screen += src.adding + src.other

	for(var/obj/screen/S in mymob.client.screen)	S.master = mymob

	return
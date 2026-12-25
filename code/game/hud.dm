/*LEFT SIDE*/
#define ui_bars   "SOUTH+8,-2"
#define ui_bars2  "SOUTH+8:16,-2"
#define ui_nurse  "SOUTH+9,-2"
#define ui_logo   "SOUTH+11:16,-2:2"

#define ui_rhand "SOUTH+1,-2"
#define ui_hand  "SOUTH+1,-1"
#define ui_lhand "SOUTH+1,0"

#define ui_rpock "SOUTH,-2"
#define ui_id    "SOUTH,-1"
#define ui_lpock "SOUTH,0"

#define ui_rshoe "SOUTH+2,-2"
#define ui_uwear "SOUTH+2,-1"
#define ui_lshoe "SOUTH+2,0"

#define ui_rsock "SOUTH+3,-2"
#define ui_bwear "SOUTH+3,-1"
#define ui_lsock "SOUTH+3,0"

#define ui_belt   "SOUTH+4,-2"
#define ui_twear  "SOUTH+4,-1"
#define ui_wallet "SOUTH+4,0"

#define ui_rglov "SOUTH+5,-2"
#define ui_neck  "SOUTH+5,-1"
#define ui_lglov "SOUTH+5,0"

#define ui_back "SOUTH+6,-2"
#define ui_mask "SOUTH+6,-1"
#define ui_suit "SOUTH+6,0"

#define ui_ears    "SOUTH+7,-2"
#define ui_head    "SOUTH+7,-1"
#define ui_glasses "SOUTH+7,0"

/*RIGHT SIDE*/
#define ui_acti "EAST+1, NORTH-3"
#define ui_pull "EAST+1, NORTH-4"
#define ui_dropbutton "EAST+1, NORTH-5"
#define ui_throw "EAST+1, NORTH-6"
#define ui_fight "EAST+1, NORTH-7"
#define ui_sleep "EAST+1, NORTH-8"
#define ui_rest "EAST+1, NORTH-9"
#define ui_health "EAST+1, NORTH-10"
#define ui_eye "EAST+1, NORTH-11"
#define ui_notes "EAST+1, NORTH-12"
#define ui_movi "EAST+1, NORTH-13"
#define ui_resist "EAST+1, NORTH-14"

obj/hud/New()
	src.instantiate()
	..()
	return

/obj/hud/var/obj/screen/action_intent
/obj/hud/var/obj/screen/move_intent

/obj/hud/proc/instantiate()

	mymob = src.loc
	ASSERT(ismob(mymob))

	if(ishuman(mymob))
		src.human_hud()
		return

	if(isnoise(mymob))
		src.noise_hud()
		return

	if(isghost(mymob))
		src.ghost_hud()
		return

	return
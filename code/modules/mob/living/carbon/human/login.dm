/mob/living/carbon/human/Login()
	..()

	update_clothing()

	if (!isturf(src.loc))
		src.client.eye = src.loc
		src.client.perspective = EYE_PERSPECTIVE
	if (src.mind && src.mind.special_role == "Sleeper")	src << sound('sound/jbsounds/grey_noise.ogg', 1, 0, C_GREY, 10)
	if (src.stat == 2)	src.verbs += /mob/proc/ghostize
	if (src.hands)	src.hands.dir = (src.hand) ? SOUTH : NORTH
	if (src.hands_selecting_icon)
		hands_selecting_icon.dir = (!src.hand) ? SOUTH : NORTH
		hands_selecting_icon.screen_loc = (!src.hand) ? ui_rhand : ui_lhand
	return
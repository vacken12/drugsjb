/mob/living/carbon/human/whisper(message as text)
	var/chat_icon = "\icon[src.headicon()] "
	message = trim(copytext(message, 1, MAX_MESSAGE_LEN))

	if (!message)	return

	log_whisper("[src.name]/[src.key] : [message]")

	if (src.muted)	return

	if (src.stat == 2)	return src.say_dead(message)

	if (src.stat)	return

	var/alt_name = ""
	if (ishuman(src) && src.name != src.real_name)	alt_name = " (as Unknown)"

	if (src.sdisabilities & 2)	return

	if (istype(src.wear_mask, /obj/item/weapon/handcuffs/tape))	return

	var/message_range = 1

	if (src.stuttering)	message = stutter(message)

	for (var/obj/O in view(message_range, src))	if (O && !istype(O, /obj/machinery/door))	O.hear_talk(src, message)

	for (var/obj/item/weapon/phone/P in src)	if((src.l_hand == P || src.r_hand == P) && P.calling)	P.speak_into(src, \
	"<I>[message]</I>")

	var/list/listening = hearers(message_range, src)
	if(istype(src.loc,/obj/closet))	for(var/mob/M in src.loc)	listening += M
	listening -= src
	listening += src
	var/list/watching  = hearers(5, src)
	watching  -= src
	watching  -= listening

	var/V = (src.disguised_as_kumakuro()) ? " style=\"color:#4038A1\"" : ""

	var/rendered = null

	if (src.mind && src.mind.special_role == "Sleeper" && src.G)
		if( !(G in listening) )
			listening += G
			watching -= G

	if (length(listening))
		if (!ishuman(src) || src.hiding_identity() || src.disguised_as_kumakuro())
			rendered = "[chat_icon]<B[V]>[src.name]</B> whispers, \"<i>[message]</i>\""
		else
			rendered = "[chat_icon]<B>[src.real_name]</B>[alt_name] whispers, \"<i>[message]</i>\""

		for (var/mob/M in listening)
			M.show_message(rendered, 2)

	for (var/mob/M in watching)
		rendered = "[chat_icon]<B>[src.name]</B> whispers something."
		M.show_message(rendered, 2)

	if (!ishuman(src) || src.hiding_identity() || src.disguised_as_kumakuro())
		rendered = "[chat_icon]<B[V]>[src.name]</B> whispers, \"<i>[message]</i>\""
	else
		rendered = "[chat_icon]<B>[src.real_name]</B>[alt_name] whispers, \"<i>[message]</i>\""

	for (var/mob/M in world)
		if (istype(M, /mob/new_player) || isnoise(M) || istype(src,/mob/living/carbon/human/lordjb) )		continue
		if (M.stat > 1 && !(M in listening))
			if(isghost(M))
				var/mob/dead/observer/G = M
				if(!G.global_ghost_ears)	continue
			M.show_message(rendered, 2)
			listening += M

	new/obj/maptexttest(message, src, 2, can_hear=listening)
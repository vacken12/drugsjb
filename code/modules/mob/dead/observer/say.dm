/mob/dead/observer/say(var/message)
	message = trim(say_emphasis(copytext(sanitize(message), 1, MAX_MESSAGE_LEN)))

	if (!message || src.muted)	return

	log_say("Ghost/[src.key] : [message]")
	. = src.say_dead(message)

	for (var/mob/M in hearers(null, null))
		var/S = 0.0
		if(iscarbon(M))
			var/mob/living/carbon/C = M
			S = floor(C.hall_cha * rand(5,50))

		if (!M.stat)
			if (prob(98- S))	return

			if (prob(60-S*2))	M << "<B>You hear a voice in your head... <I>[message]</I>"
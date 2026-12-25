/mob/proc/say()
	return

/mob/proc/whisper()
	return

/mob/verb/say_verb(message as text)
	set name = "Say"
	usr.say(message)

/mob/new_player/say_verb(message as text)
	set hidden = 1

	usr.ooc(message)

/mob/proc/say_dead(var/message)
	var/name = src.real_name
	var/alt_name = ""
	var/chat_icon = ""

	if (ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.name != H.real_name)	alt_name = " (as Unknown)"
		chat_icon = "\icon[src.headicon(X=1)] "
	else if (isghost(src))
		var/mob/dead/observer/O = src
		if(O.corpse && ishuman(O.corpse))	chat_icon = "\icon[O.corpse.headicon(X=1)] "
		else								chat_icon = "\icon[icon('icons/mob/JB_chaticon.dmi',"GHOST")] "
		name = "Ghost"
		alt_name = " ([src.real_name])"
	else if (!ishuman(src))
		name = src.name

	var/message_backup = message
	message = src.say_quote(say_emphasis(message))

	var/rendered = "<I><span class='game deadsay'>[chat_icon]<B>[name]</B>[alt_name] [message]</span></I>"
	var/list/heard = list()

	for (var/mob/M in world)
		if (istype(M, /mob/new_player))	continue
		if (M.stat == 2 || (M.client && M.client.holder) || isnoise(M) || \
		(M.see_invisible == SEE_INVISIBLE_OBSERVER && get_dist(M, src) <= world.view) )
			M.show_message(rendered, 2)
			src << sound('sound/jbsounds/talk_ghost.ogg',volume=20)
			heard += M

	new/obj/maptexttest(message_backup, src, can_hear=heard)

/mob/proc/say_quote(var/text)
	if (src.stat == 2)			return "wails, \"[text]\""

	var/custom = findtext(text, "*")
	if (custom && custom != length(text) && custom == findlasttext(text, "*"))
		var/comma = (text2ascii(copytext(text, custom-1, custom)) in list(33,44,45,46,58,59,63,126)) ? "" : ","
		return "[copytext(text, 1, custom)][comma] \"[copytext(text, custom+1)]\""

	var/ending = copytext(text, length(text))
	if (src.stuttering)			return "stammers, \"[text]\""
	if (ending == "?")			return "asks, \"[text]\""
	else if (ending == "!")		return "exclaims, \"[text]\""

	if(src.reagents && src.reagents.has_reagent("beer"))	return "[pick("slurs", "mumbles", "babbles")], \"[text]\""

	return "says, \"[text]\"";

/mob/proc/emote(var/act)
	return

/mob/proc/say_test(var/text)
	var/ending = copytext(text, length(text)-1, length(text))
	if		(ending == "?")	return "1"
	else if	(ending == "!")	return "2"
	return "0"

#define ENCODE_HTML_EMPHASIS(i, c, h, x) var/static/regex/##x = regex("[c](.+?)[c]", "g"); i = x.Replace_char(i, "<[h]>$1</[h]>")
/atom/movable/proc/say_emphasis(input)
	ENCODE_HTML_EMPHASIS(input, "\\_", "i", italics)
	ENCODE_HTML_EMPHASIS(input, "\\+", "b", bold)
	return input
#undef ENCODE_HTML_EMPHASIS
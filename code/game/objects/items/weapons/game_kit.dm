/obj/item/weapon/game_kit
	name = "gaming board"
	icon = 'icons/obj/items.dmi'
	icon_state = "game_kit"
	desc = "You get a little smarter just looking at it and a little dumber trying to use it."
	var/selected = "CR"
	var/board_stat = "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"
	var/data = ""
	var/base_url = "http://svn.slurm.us/public/spacestation13/misc/game_kit"
	item_state = "sheet-metal"
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')

	w_class = 5.0
	throwforce = 0.0

/obj/item/weapon/game_kit/proc/parse_piece(piece)
	switch (piece)
		if("remove")return "Removing"

		if("CB")	return "Black Checkers"
		if("CR")	return "Red Checkers"

		if("BR")	return "Black Rook"
		if("BN")	return "Black Knight"
		if("BI")	return "Black Bishop"
		if("BQ")	return "Black Queen"
		if("BK")	return "Black King"
		if("BP")	return "Black Pawn"

		if("WR")	return "White Rook"
		if("WN")	return "White Knight"
		if("WI")	return "White Bishop"
		if("WQ")	return "White Queen"
		if("WK")	return "White King"
		if("WP")	return "White Pawn"
		else
			var/num_a = ascii2text(text2num(copytext(piece,1,2))+64)
			var/num_b = 9 - text2num(copytext(piece,-1))
			return "[num_a] [num_b]"
	return piece

/obj/item/weapon/game_kit/MouseDrop(mob/user as mob)
	if (user == usr && !usr.restrained() && !usr.stat && (usr.contents.Find(src) || in_range(src, usr)))
		if (usr.hand && !usr.l_hand)		spawn (0)	src.attack_hand(usr, 1, 1)
		else if (!usr.hand && !usr.r_hand)	spawn (0)	src.attack_hand(usr, 0, 1)

/obj/item/weapon/game_kit/proc/update()
	var/dat = "<HTML><BODY><CENTER>\[<a href='?src=\ref[src];mode=hia'>[src.selected ? "Selected: [parse_piece(selected)]" : "Nothing Selected"]</a>\] \[<a href='?src=\ref[src];mode=remove'>Toggle Remove</a>\]</CENTER><HR>"

	dat += "<table width=256 border=0 height=256 cellspacing=0 cellpadding=0 align=\"left\" style=\"border:1px solid\">"
	for (var/y = 1 to 8)
		dat += "<tr>"
		for (var/x = 1 to 8)
			var/color = (y + x) % 2 ? "#999999" : "#ffffff"
			var/piece = copytext(src.board_stat, ((y - 1) * 8 + x) * 2 - 1, ((y - 1) * 8 + x) * 2 + 1)

			dat += "<td>"
			dat += "<td style='background-color:[color]' width=32 height=32>"
			dat += "<a href='?src=\ref[src];s_board=[x] [y]'><img src='[src.base_url]/board_[piece != "BB" ? piece : "none"].png' width=32 height=32 border=0>"
			dat += "</td>"
		dat += "</tr>"
	dat += "</table>"

	dat += "<div style=\"text-align: right;\"<HR><B>Chips:</B><BR>"
	for (var/piece in list("CB", "CR"))
		dat += "<a href='?src=\ref[src];s_piece=[piece]'><img src='[src.base_url]/board_[piece].png' width=32 height=32 border=0></a>"

	dat += "<BR><BR><B>Chess pieces:</B><BR>"
	for (var/piece in list("WP", "WK", "WQ", "WI", "WN", "WR"))
		dat += "<a href='?src=\ref[src];s_piece=[piece]'><img src='[src.base_url]/board_[piece].png' width=32 height=32 border=0></a>"

	dat += "<br>"
	for (var/piece in list("BP", "BK", "BQ", "BI", "BN", "BR"))
		dat += "<a href='?src=\ref[src];s_piece=[piece]'><img src='[src.base_url]/board_[piece].png' width=32 height=32 border=0></a>"

	dat += "</div></BODY></HTML>"
	src.data = dat

/obj/item/weapon/game_kit/attack_hand(mob/user as mob, unused, flag)
	if (flag)	return ..()
	else
		user.machine = src
		if (!src.data)	update()
		user << browse(src.data, "window=game_kit;size=550x350;can_resize=0")
		onclose(user, "game_kit")
		return
	return

/obj/item/weapon/game_kit/Topic(href, href_list)
	..()
	if ((usr.stat || usr.restrained()))	return

	if (usr.contents.Find(src) || (in_range(src, usr) && istype(src.loc, /turf)))
		if (href_list["s_piece"])		selected = href_list["s_piece"]
		else if (href_list["mode"])		selected = (href_list["mode"] == "remove") ? "remove" : null
		else if (href_list["s_board"])
			if (!selected)		selected = href_list["s_board"]
			else
				var/tx = text2num(copytext(href_list["s_board"], 1, 2))
				var/ty = text2num(copytext(href_list["s_board"], 3, 4))
				if ((copytext(src.selected, 2, 3) == " " && length(src.selected) == 3))
					var/sx = text2num(copytext(src.selected, 1, 2))
					var/sy = text2num(copytext(src.selected, 3, 4))
					var/place = ((sy - 1) * 8 + sx) * 2 - 1
					src.selected = copytext(src.board_stat, place, place + 2)
					if(src.selected != "BB")	playsound(src.loc, 'sound/jbsounds/chessboard.ogg', 60)
					if (place == 1)			board_stat = "BB[copytext(board_stat, 3, 129)]"
					else if (place == 127)	board_stat = "[copytext(board_stat, 1, 127)]BB"
					else if (place)			board_stat = "[copytext(board_stat, 1, place)]BB[copytext(board_stat, place + 2, 129)]"
					place = ((ty - 1) * 8 + tx) * 2 - 1
					if (place == 1)			board_stat = "[selected][copytext(board_stat, 3, 129)]"
					else if (place == 127)	board_stat = "[copytext(board_stat, 1, 127)][selected]"
					else if (place)			board_stat = "[copytext(board_stat, 1, place)][selected][copytext(board_stat, place + 2, 129)]"
					src.selected = null
				else if (src.selected == "remove")
					var/place = ((ty - 1) * 8 + tx) * 2 - 1
					if (place == 1)			board_stat = "BB[copytext(board_stat, 3, 129)]"
					else if (place == 127)	board_stat = "[copytext(board_stat, 1, 127)]BB"
					else if (place)			board_stat = "[copytext(board_stat, 1, place)]BB[copytext(board_stat, place + 2, 129)]"
				else if (length(src.selected) == 2)
					playsound(src.loc, 'sound/jbsounds/chessboard2.ogg', 60)
					var/place = ((ty - 1) * 8 + tx) * 2 - 1
					if (place == 1)			board_stat = "[selected][copytext(src.board_stat, 3, 129)]"
					else if (place == 127)	board_stat = "[copytext(src.board_stat, 1, 127)][selected]"
					else if (place)			board_stat = "[copytext(board_stat, 1, place)][selected][copytext(board_stat, place + 2, 129)]"
		update()
		for(var/mob/M in viewers(1, src))	if ((M.client && M.machine == src))	src.attack_hand(M)
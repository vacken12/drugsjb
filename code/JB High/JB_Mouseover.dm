/obj/overlay/nametag
	maptext = null
	layer = 15 //behind blind.layer
	maptext_width  = 480
	maptext_height = 480
	screen_loc = "NORTH,WEST"

client/var/obj/overlay/nametag/screen_text

client/New()
	..()
	screen_text = new/obj/overlay/nametag(src.screen)
	src.screen += screen_text

client/MouseEntered(atom/A)
	..()
	if(istype(A,/atom/movable) && A.name)
		screen_text.alpha = 255
		screen_text.maptext = "<CENTER><B><FONT SIZE=2 style=\"text-shadow: 4px 4px 3px red;\">[capitalize(A.name)]</FONT></B></CENTER>"
		if(istype(A,/obj/screen))
			var/obj/screen/S = A
			if(S.master == src.mob && S.hover_color)
				animate(S, transform = null, color=S.hover_color,  time = 3, easing = SINE_EASING)
				src << sound('sound/jbsounds/buttonhover.ogg', volume=10)
		else if(ishuman(A) && src.mouse_pointer_icon == 'icons/misc/cursor.dmi')
			src.mouse_pointer_icon = 'icons/misc/cursor1.dmi'
		if(!locate(screen_text) in src.screen)	src.screen += screen_text

client/MouseExited(atom/A)
	..()
	if(istype(A,/atom/movable) && A.name)
		animate(screen_text, transform = null, alpha=0, time = 10)
		if(istype(A,/obj/screen))
			var/obj/screen/S = A
			if(S.master == src.mob)	animate(S, transform = null, color=initial(color), time = 3, easing = SINE_EASING)
		else if(ishuman(A) && src.mouse_pointer_icon == 'icons/misc/cursor1.dmi')
			src.mouse_pointer_icon = 'icons/misc/cursor.dmi'
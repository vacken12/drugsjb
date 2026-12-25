/obj/decal/dojo
	name = ""
	desc = ""
	icon = 'icons/obj/dojo.dmi'
	anchored = 1.0
	density = 0.0
	layer = OBJ_LAYER

	cables
		name = "cables"
		icon = 'icons/misc/dojo.dmi'
		icon_state = "cables"
		desc = "You've lost many valuable downloads from tripping over them."
		gender = PLURAL
		layer = TURF_LAYER
	books
		name = "magazines"
		icon = 'icons/misc/dojo.dmi'
		icon_state = "books"
		desc = "Otaku tabloids, you pick them up during konbini runs so you can get mad at the articles. Sometimes includes free posters."
		gender = PLURAL
		layer = TURF_LAYER
	rack
		name = "rack"
		icon = 'icons/misc/dojo.dmi'
		desc = "The humble home of your countless daughters, sisters, and wives."
		icon_state = "dividers"
		pixel_x = 90
		pixel_y = 85
	boxes
		name = "boxes"
		icon = 'icons/misc/dojo.dmi'
		icon_state = "boxes"
		desc = "You figure these'll be worth something one day."
		gender = PLURAL
		pixel_x = 24
		pixel_y = 32
	trash
		name = "trash"
		icon = 'icons/misc/dojo.dmi'
		icon_state = "futon"
		desc = "You only missed the window of time at the collection post once before all this started piling up."
		layer = MOB_LAYER + 0.1

	computer
		name = "computer"
		icon = 'icons/misc/dojo.dmi'
		icon_state = "terminal"
		desc = "You happen to be somewhat of a mass murderer here too."
		layer = OBJ_LAYER - 0.1
		attack_hand(mob/user)
			if(!istype(user, /mob/living/carbon/human/lordjb) || !ticker || (ticker && ticker.mode.name != "Delirium") )	return

			var/C = file2text("icons/pc/D/D/channel/channel.html")
			if (C && user.client)
				if(icon_state == "terminal")
					user << "<CENTER>Your computer's screen lights up as you hover your hand over the mouse.\
					<BR>It must've been on for a while.</CENTER>"
					icon_state = "terminal2"
				for(var/A in list('icons/pc/D/D/channel/1.jpg','icons/pc/D/D/channel/2.jpg','icons/pc/D/D/channel/3.jpg',\
'icons/pc/D/D/channel/4.jpg','icons/pc/D/D/channel/5.png','icons/pc/D/D/channel/6.jpg','icons/pc/D/D/channel/7.png') )	user << browse_rsc(A)
				user << browse(C, "window=delirium_pc;size=1280x720;can_resize=0;")



	daki
		name = "dakimakura of my Waifu"
		icon_state = "daki1"
		desc = "She whispers sweet nothings into your ear as you fall asleep, the covers starting to get damaged from oils."
		pixel_x = 14
		layer = MOB_LAYER + 0.2
	futon
		name = "futon"
		icon_state = "futon"
		desc = "This used to be covered in H-game boxes, luckily you can sleep here now."
		cover
			icon_state = "futoncover"
			layer = MOB_LAYER + 0.1
	ashtray
		name = "ashtray"
		icon_state = "ashtray"
		desc = "Sadly with your bad habit the lingering smell of cigarettes clings to most of your figures."
	tower
		name = "computer tower"
		icon_state = "pctower"
		desc = "Before you collected otaku merch you inherited a collection of electronics from your father."
		pixel_y = 21
	posterbox
		name = "box of rolled-up posters"
		icon_state = "posters"
		desc = "Your flat isn't big enough for most of these, but they're all official and slowly accruing resale value."
		pixel_y = 14
		layer = OBJ_LAYER + 0.1
	tprolls
		name = "leftovers"
		icon_state = "trash"
		desc = "Plastic bags that carried your konbini dinners. Consider putting this one over your head."
		pixel_x = 14
	ramen
		name = "deceased ramen"
		icon_state = "ramen"
		desc = "At this point, it's just part of the decor."
		pixel_x = -7
	bottles
		name = "plastic bottles"
		icon_state = "bottles"
		desc = "What idiot made this mess, anyway? Oh, right! Fwehehe."
		pixel_y = 8
	tshirt
		name = "t-shirt"
		icon_state = "tetoshirt"
		desc = "You're pretty sure it's a bootleg, but you still used to wear it with pride."
		miku
			icon_state = "mikushirt"
			pixel_y = -5
			desc = "You got this at a concert, if only you still had the lightsticks."
	xtc
		name = "album"
		icon_state = "album"
		desc = "It's always been the same."
		pixel_y = 7
	door
		name = "door"
		icon = 'icons/turf/JB1.dmi'
		icon_state = "dojodoor"
		desc = "I'll just stay here - no need for a konbini run when I have plenty of soda and chips stocked up."
	blinds
		name = "blinds"
		icon = 'icons/turf/JB1.dmi'
		icon_state = "dojo1"
		dir = NORTHWEST
		desc = "They can't see me through my window shades, just like I'm not even there."
	backbeako
		name = "dakimakura"
		icon_state = "daki2"
		desc = "2way tricot, too precious to hug. You won this cover in an online auction."
	mistymay
		name = "poster of my Waifu"
		icon_state = "poster1"
		desc = "Look up to her for guidance."
		pixel_x = 17
		pixel_y = 4
	beach
		name = "beach poster"
		icon_state = "poster2"
		desc = "I've finally escaped my own Endless eight..."
		pixel_y = 10
	shelf
		name = "shelf"
		icon_state = "shelf"
		desc = "Like Atlas, holds the weight of The World."
	vcr
		name = "VCR"
		icon_state = "vcr"
		desc = "You can't rewind, you've gone too far."
	dumbbell
		name = "1kg dumbbell"
		icon_state = "dumbbell"
		desc = "A pathetic reminder of failed resolutions."


	figure
		name = "figure"
		layer = OBJ_LAYER + 0.1
		saber
			name = "Knightly Figure"
			icon_state = "figure1"
			desc = "She came with a sword, it's just invisible."
			pixel_y = 24
			pixel_x = -6
		madoka
			name = "Magical Girl Figure"
			icon_state = "figure2"
			desc = "You're really starting to relate to her after that mess..."
			pixel_y = 24
			pixel_x = 4
		asuka
			name = "Pilot Figure"
			icon_state = "figure3"
			desc = "You're feeling the strong urge to strangle her right about now."
			pixel_y = 23
			pixel_x = 14
		dokuro
			name = "Angel Figure"
			icon_state = "figure4"
			desc = "pipirupirupirupipirupi~"
			pixel_y = 10
			pixel_x = -7
		vaski
			name = "Gun Girl Figure"
			icon_state = "figure5"
			desc = "Her chibi variant is way cuter, but this one's cast off. (And cheaper...)"
			pixel_y = 10
			pixel_x = 4
		rena
			name = "Kyute Figure"
			icon_state = "figure6"
			desc = "You were finally able to TAKE HER HOME!!!"
			pixel_y = 10
			pixel_x = 15
		saya
			name = "Eldritch Figure"
			icon_state = "figure7"
			desc = "She's the one who told you to do all that!"
			pixel_y = -2
			pixel_x = -7
		hiyori
			name = "Guilty Figure"
			icon_state = "figure8"
			desc = "This one just showed up one day... Her uniform seems familiar to you."
			pixel_y = -2
			pixel_x = 5
		kanako
			name = "Psychotic Figure"
			icon_state = "figure9"
			desc = "If you could remember anything, you'd probably relate to her."
			pixel_y = -2
			pixel_x = 16
		miku
			name = "Popstar Sensation Figure"
			icon_state = "figureX"
			desc = "Even your favorite idol is 2D."
			pixel_x = 21
			pixel_y = 7

/obj/light/real
	brightness_color = "#7F6A00"
	brightness_power = 2
	brightness_range = 8
	invisibility = INVISIBILITY_OBSERVER+40

/area/realworld
	name = "?"
	icon_state = "sauna"

/mob/living/carbon/human/lordjb
	name = "Boy A"
	real_name = "Boy A"
	icon = 'icons/mob/mob.dmi'
	icon_state = "Lord JB"
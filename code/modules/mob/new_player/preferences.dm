datum/preferences
	var/real_name
	var/gender = MALE
	var/description  = ""

	var/be_syndicate = 1
	var/accessory = "Random"
	var/acc_color = "#FFFFFF"
	var/accessories[4]

	var/h_style = "Shinji"

	var/e_color = "#000000"
	var/h_color = "#000000"
	var/s_tone = 0.0
	var/f_size = 0.0

	var/icon/preview_icon = null
	var/preview_dir = SOUTH

	New()
		randomize_name()
		if(prob(50))	randomize_acce()
		..()

	proc/randomize_name()
		if (gender == MALE)
			real_name = capitalize(pick(first_names_male) + " " + capitalize(pick(last_names)))
		else
			real_name = capitalize(pick(first_names_female) + " " + capitalize(pick(last_names)))

	proc/randomize_acce()
		var/list/acs = list("Square Glasses","Spiral Glasses","Eyepatch","Sunglasses")
		var/list/m_acs = list("Hachimaki","Cap","Badass Triangles")
		var/list/f_acs = list("Ribbon","Tomboy")
		var/list/g_acs = acs + m_acs + f_acs
		accessory = "Random"
		accessories = list(pick(g_acs), "", "", "")
		if(accessories[1] in m_acs)
			accessories[2] = accessories[1]
			accessories[1] = pick(acs)
		if(accessories[1] in f_acs)
			accessories[3] = accessories[1]
			accessories[1] = pick(acs)

	proc/update_preview_icon()
		del(src.preview_icon)

		var/g = "m"
		if (src.gender == MALE)			g = "m"
		else if (src.gender == FEMALE)	g = "f"

		src.preview_icon = new/icon('icons/mob/human.dmi', "body_[g]", preview_dir)

		// Fix invalid hairs
		if(g == "m" && !(src.h_style in male_hairstyles))			src.h_style = pick(male_hairstyles)
		else if(g == "f" && !(src.h_style in female_hairstyles))	src.h_style = pick(female_hairstyles)

		// Fix invalid colours
		if(!src.h_color)	src.h_color = "#000000"
		if(!src.e_color)	src.e_color = "#000000"

		// Skin tone
		if(src.s_tone >= 0)	src.preview_icon.Blend(rgb(src.s_tone, src.s_tone, src.s_tone), ICON_ADD)
		else				src.preview_icon.Blend(rgb(-src.s_tone,  -src.s_tone,  -src.s_tone), ICON_SUBTRACT)

		var/icon/clothes = new/icon('icons/mob/mob.dmi', "preview-[g]", preview_dir)
		src.preview_icon.Blend(clothes, ICON_OVERLAY)

		var/icon/eyes_s = new/icon('icons/mob/human_face.dmi', "eyes", preview_dir)
		eyes_s.Blend(e_color, ICON_ADD)
		src.preview_icon.Blend(eyes_s, ICON_OVERLAY)


		var/icon/hair_s = new/icon('icons/mob/human_face.dmi', h_style, preview_dir)
		if(src.accessories[4] && accessory == "Tomboy")	hair_s = icon('icons/mob/human_face.dmi', src.accessories[4], preview_dir)
		hair_s.Blend(h_color, ICON_ADD)
		src.preview_icon.Blend(hair_s, ICON_OVERLAY)

		var/icon/acce_s = new/icon('icons/mob/H_acc.dmi', accessory, preview_dir)
		if(accessory == "Ribbon" && acc_color)	acce_s.Blend(acc_color, ICON_MULTIPLY)
		if(accessory != "Random" && accessory != "None")	src.preview_icon.Blend(acce_s, ICON_OVERLAY)

		del(acce_s)
		del(hair_s)
		del(eyes_s)

	proc/ShowChoices(mob/user)
		update_preview_icon()
		user << browse_rsc(preview_icon, "previewicon.png")
		user << browse_rsc('icons/BG1.png', "BG.png")
		var/f_menu = ""

		if(src.gender == FEMALE && (user.key in patrons))
			f_menu += " (<a style=\"color:red;\" href=\"byond://?src=\ref[user];preferences=1;f=input\">F</a>)"

		var/dat = "<html><head><meta charset=\"utf-8\" /><style>a{transition: filter 0.16s ease;}a:hover{filter: brightness(0.3);}\
a.b:hover{filter:none;}</style></head><body style=\"background:url(\'BG.png\')\"><BR><BR><BR>"
		dat += "(<a href=\"byond://?src=\ref[user];preferences=1;real_name=random\">&reg;</A>) "
		dat += "<a href='byond://?src=\ref[user];preferences=1;dir=1' class='b'><img src=previewicon.png height=96 width=96 ALIGN=\"right\" \
style=\"image-rendering: pixelated;\"></a>"
		dat += "<b>Name:</b> <a href=\"byond://?src=\ref[user];preferences=1;real_name=input\">[src.real_name]</a><br>"
		dat += "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&thinsp;\
		<b>Gender:</b> <a href=\"byond://?src=\ref[user];preferences=1;gender=input\" style=\"color:[gender == MALE ? "blue" : "hotpink"]\">\
		[gender == MALE ? "Male" : "Female"]</a>[f_menu]<br>"
		dat += "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&thinsp;\
		<b>Accessory:</b> <a href='byond://?src=\ref[user];preferences=1;accessory=input'>[src.accessory]</a><br>"

		dat += "(<a href=\"byond://?src=\ref[user];preferences=1;s_tone=random\">&reg;</A>) \
		Skin Tone: <a href='byond://?src=\ref[user];preferences=1;s_tone=input'>[-src.s_tone + 35]/55</a><br>"
		dat += "(<a href=\"byond://?src=\ref[user];preferences=1;h_style=random\">&reg;</A>) \
		Hair Style: <a href='byond://?src=\ref[user];preferences=1;h_style=input'>[src.h_style]</a><br>"
		dat += "(<a href=\"byond://?src=\ref[user];preferences=1;hair=random\">&reg;</A>) \
		Hair Color: <a href='byond://?src=\ref[user];preferences=1;hair=input' style=\"color:[h_color]\">[uppertext(h_color)]</a><br>"
		dat += "(<a href=\"byond://?src=\ref[user];preferences=1;eyes=random\">&reg;</A>) \
		Eye Color: <a href='byond://?src=\ref[user];preferences=1;eyes=input' style=\"color:[e_color]\">[uppertext(e_color)]</a><br>"
		dat += "<hr><center>"

		if (!IsGuestKey(user.key))
			dat += "\[<a href='byond://?src=\ref[user];preferences=1;desc=1'>Description</a>\]  "
			dat += "\[<a href='byond://?src=\ref[user];preferences=1;load=1'>Load Setup</a>\]  "
			dat += "\[<a href='byond://?src=\ref[user];preferences=1;save=1'>Save Setup</a>\]  "

		dat += "\[<a href='byond://?src=\ref[user];preferences=1;reset_all=1'>Reset Setup</a>\]</center>"
		dat += "</body></html>"
		user << browse(dat, "window=preferences;size=460x250;can_resize=0")

	proc/process_link(mob/user, list/link_tags)
		if(link_tags["save"] || link_tags["load"] || link_tags["reset_all"] || link_tags["desc"])
			user << sound('sound/jbsounds/buttonclick.ogg', volume=65)
		else
			user << sound('sound/jbsounds/buttonclick2.ogg', volume=65)

		if (link_tags["real_name"])
			var/new_name

			switch(link_tags["real_name"])
				if("input")
					new_name = trim(input(user, "Your name, please.", "Character Generation")  as text)
					var/list/bad_characters = list("_", "?", "/", "+", "'", "\"", "<", ">", ":", "*", ";", "[", "]", "{", "}", "|", "\\")
					for(var/c in bad_characters)	new_name = dd_replacetext(new_name, c, "")
					if(!new_name || (new_name == "Unknown") || new_name == "Kumakuro" || new_name == "Boy A")
						user << 'sound/jbsounds/okdesuka.ogg'
						alert("Don't do this")
						return

				if("random")
					if (src.gender == MALE)
						new_name = capitalize(pick(first_names_male) + " " + capitalize(pick(last_names)))
					else
						new_name = capitalize(pick(first_names_female) + " " + capitalize(pick(last_names)))
			if(new_name)
				if(length(new_name) >= 26)	new_name = copytext(new_name, 1, 26)
				src.real_name = new_name

		if (link_tags["accessory"])
			var/r_pick

			if(accessories[3] && gender == FEMALE)		r_pick = accessories[3]
			else if(accessories[2] && gender == MALE)	r_pick = accessories[2]
			else										r_pick = accessories[1]

			var/new_accessory = input(user, "Choose your accessory.", "Character Generation")  as null|anything in \
			list(r_pick, "Random", "None")

			if(new_accessory)
				if( ( src.gender == FEMALE && (new_accessory in list("Hachimaki", "Cap")) ) || \
				( src.gender == MALE && (new_accessory in list("Ribbon","Tomboy")) ) ) return
				src.accessory = new_accessory

			if(src.accessory == "Tomboy")
				var/N = input(user, "Choose your hairstyle.", "Character Generation", accessories[4])  as null|anything in list("Otenba",\
male_hairstyles[2], male_hairstyles[3], male_hairstyles[4], male_hairstyles[5], male_hairstyles[11],male_hairstyles[13],male_hairstyles[14],\
male_hairstyles[15],male_hairstyles[18],male_hairstyles[19],male_hairstyles[21],male_hairstyles[22],male_hairstyles[27],male_hairstyles[28],\
male_hairstyles[29],male_hairstyles[30],male_hairstyles[31],male_hairstyles[32],male_hairstyles[34],male_hairstyles[35],male_hairstyles[37],\
male_hairstyles[39],male_hairstyles[40],male_hairstyles[41],male_hairstyles[43],male_hairstyles[44],male_hairstyles[46],male_hairstyles[47],\
male_hairstyles[52],male_hairstyles[53],male_hairstyles[55])
				if (N)	src.accessories[4] = N

			else if(src.accessory == "Ribbon")
				var/C = input(user, "Choose your ribbon's color.", "Character Generation", acc_color) as null|color
				if(C)	src.acc_color = C


		if (link_tags["hair"])
			switch(link_tags["hair"])
				if("input")
					var/new_hair = input(user, "Choose your hair color.", "Character Generation", h_color) as null|color
					if(new_hair)
						src.h_color = new_hair

				if("random")
					src.h_color = rgb(rand(0,255),rand(0,255),rand(0,255))

		if (link_tags["eyes"])
			switch(link_tags["eyes"])
				if("input")
					var/new_eyes = input(user, "Choose your eye color.", "Character Generation", e_color) as null|color
					if(new_eyes)
						src.e_color = new_eyes

				if("random")
					src.e_color = rgb(rand(0,255),rand(0,255),rand(0,255))

		if (link_tags["s_tone"])
			switch(link_tags["s_tone"])
				if("input")
					var/new_tone = input(user, "Choose your skin tone. (1-55)\n(1 = vampire -- 35 = normal -- 55 = okinawan)", \
					"Character Generation") as num

					if (new_tone)
						src.s_tone = max(min(round(new_tone), 55), 1)
						src.s_tone =  -src.s_tone + 35

				if("random")
					src.s_tone = -(rand(1,55)) + 35

		if (link_tags["h_style"])
			switch(link_tags["h_style"])
				if("input")
					var/N = input(user, "Choose your hairstyle.", "Character Generation", h_style) as null|anything \
					in (gender == MALE) ? male_hairstyles : female_hairstyles
					if (N)	src.h_style = N

				if("random")
					src.h_style = (gender == MALE) ? pick(male_hairstyles) : pick(female_hairstyles)

		if (link_tags["gender"])
			if (src.gender == MALE)
				src.gender = FEMALE
				h_style = pick(female_hairstyles)
			else
				src.gender = MALE
				h_style = pick(male_hairstyles)
			accessory = "Random"
			randomize_name()

		if (link_tags["desc"])
			var/list/b = list("He sports a stupid grin on his face.","His hair is messy and his clothes are disheveled.","Her eyes seem to \
laugh at you.","She seems shorter than average.","He seems taller than you.","Her jewelry looks very expensive.","He has a scar under his \
left eye.","She walks with a limp.","Her eyes dart around nervously.","He smells faintly of nicotine.","Her face is dotted with freckles.",\
"He doesn't seem to blink.","His posture and glasses are perfectly crooked.")
			var/a = pick(b)
			b.Remove(a)

			var/D = trim(input(user, "Descriptions are written in 3rd person and must only feature observable in-character information about \
the Student.\n\nThey are unnecessary and only meant for minor details.\nThere is a 50 character limit to impose brevity.\nDescriptions are \
not saved and get reset with every new round or connection to prevent character repetition.\n\nExamples:\n	\"[pick(b)]\"\n	\"[a]\"", \
"Character Generation", description) as text)
			D = copytext(D, 1, 51)
			if(description == D || (!description && !D))	return
			description = D
			user << (description ? "<B>Description:</B> <I>[D]</I>" : "<B>Erased description.</B>")
			user << sound('sound/jbsounds/buttonclick.ogg', volume=65)

		if (link_tags["b_syndicate"])
			src.be_syndicate = !( src.be_syndicate )

		if (link_tags["dir"])
			src.preview_dir = turn(src.preview_dir, 90)
			src.update_preview_icon()

		if (link_tags["f"])
			if(!(user.key in patrons))	return
			switch(link_tags["f"])
				if("input")
					var/new_size = input(user, "Choose your F-size in cm.\n0 to F-Cancel.", "Character Generation", src.f_size) as null|num

					if (isnum(new_size))
						new_size = min(9002,max(0,new_size))
						src.f_size = new_size

		if(!IsGuestKey(user.key))
			if(link_tags["save"])
				src.savefile_save(user)

			else if(link_tags["load"])
				if (!src.savefile_load(user, 0))
					alert(user, "You do not have a savefile.")
				else
					src.accessory = "Random"

		if (link_tags["reset_all"])
			gender = MALE
			randomize_name()

			h_style = "Shinji"
			h_color = "#000000"
			e_color = "#000000"
			s_tone = 0.0
			accessory = "Random"

		src.ShowChoices(user)

	proc/copy_to(mob/living/carbon/human/character)
		character.real_name = real_name
		character.description = description
		character.gender = gender

		character.accessory = accessory
		if(accessory == "Tomboy" && accessories[4])	character.accessory = "Tomboy;[accessories[4]]"
		else if(accessory == "Ribbon" && acc_color)	character.accessory = "Ribbon;[acc_color]"

		character.e_color = e_color

		character.h_color = h_color

		character.s_tone = s_tone

		character.h_style = h_style

		if(f_size && character.gender == FEMALE)	character.d_size = f_size

		character.update_body()

var/list/patrons = list()
datum/mind
	var/key
	var/mob/current
	var/mob/accomplice
	var/accomplice_to = ""
	var/memory
	var/hate

	var/assigned_role
	var/special_role

	var/list/datum/objective/objectives = list()
	var/list/relations = list()

	proc/transfer_to(mob/new_character)
		if(current)	current.mind = null

		new_character.mind = src
		current = new_character

		new_character.key = key

	proc/store_memory(new_text)
		memory += "[new_text]"

	proc/show_memory(mob/recipient)
		recipient << browse_rsc('icons/COOL1.gif', "gif.gif")
		var/output = "<HTML><HEAD><meta charset=\"utf-8\" /><STYLE>hr{border: 1px dashed silver;}\
		body{font-size:14px;background-color:black;color:red;font-family:'Courier New',monospace;background:url(\'gif.gif\')}\
		</STYLE></HEAD><BODY><CENTER><B>[current.real_name]'s Memory</B><HR>"
		output += memory

		if(objectives.len>0)
			output += "<B>Objectives:</B><BR>"

			var/obj_count = 1
			for(var/datum/objective/objective in objectives)
				output += "<B>Objective #[obj_count]</B>: [objective.explanation_text]"
				obj_count++

		for(var/A in humans)
			if(!findtext(output, A))	continue
			recipient << browse_rsc(humans[A], "[A].png")

			var/P = 1
			while( (P = findtext(output, "ICONSTATE='[A]'", P)) )
				if(copytext(output, P-2, P-1) == "\]")	output = replacetext(output, "SRC=\[0x0\] ICONSTATE='[A]'>", "SRC='[A].png'>" )
				P++

			P = 1
			while( (P = findtext(output, "\]> <B>[A]</B>", P)) )
				if(copytext(output, P-14, P-10) == "SRC=")	output = replacetext(output, copytext(output, P-14, P+1), "SRC='[A].png'")
				P++


		recipient << browse(output,"window=memory;size=550x400")

	proc/set_relations()
		var/list/L = list("Best Friend","Clubmate","Sworn Enemy","Partner in Crime","Group Member","Rival","Idol","Bully","Senpai","Mentor")
		var/list/possible_minds = shuffle(ticker.minds)

		for(var/datum/mind/M in possible_minds)
			if(relations.len >= 3 || !ticker.minds.len)	break
			if(M == src || !M.current || !ismob(M.current) || src.relations[M.current.real_name] || M.relations.len >= 3)	continue
			if(M.current.real_name == src.hate || M.hate == src.current.real_name)	continue

			var/mob/M2 = M.current
			if(M2.gender == FEMALE || M2.gender != current.gender)	L.Add("Crush")
			if(M2.gender != current.gender)	L.Add("Childhood Best Friend")

			var/rel = pick(L)
			var/c_rel = rel
			switch(rel)
				if("Idol")			c_rel = "Fan"
				if("Bully")			c_rel = "Bully Victim"
				if("Crush")			c_rel = "Secret Admirer"
				if("Senpai")		c_rel = "Kouhai"
				if("Mentor")		c_rel = "Protege"
				if("Girlfriend")	c_rel = "[(current.gender == MALE) ? "Boy" : "Girl"]friend"

			src.relations[M2.real_name] = rel
			M.relations[current.real_name] = c_rel

			current << "<CENTER>\icon[M2.headicon()] &nbsp;<B>[M2.real_name]</B> is my <B>[rel]</B>.</CENTER>"
			if(c_rel != "Secret Admirer")
				M2 << "<CENTER>\icon[current.headicon()] &nbsp;<B>[current.real_name]</B> is my <B>[c_rel]</B>.</CENTER>"
			else	M2 << "<CENTER>[SSEX]I have a secret admirer.[_S]</CENTER>"


		var/list/allowed_relations = list("Best Friend", "Crush", "Partner in Crime", "Group Member", "Mentor", "Protege")

		var/put_hr = 0
		for(var/A in src.relations)
			var/mob/living/carbon/human/H = findname(A)
			if(ishuman(H))
				if(src.relations[H.real_name] == "Secret Admirer")	src.store_memory("<B>I have a secret admirer</B>.<BR>")
				else	src.store_memory("[chaticon(A)] is my <B>[src.relations[H.real_name]]</B>.<BR>")
				put_hr = 1

		if(put_hr)	src.store_memory("<HR>")
		put_hr = 0

		var/mob/living/carbon/human/X = (ishuman(current) ? current : null)
		for(var/A in src.relations)
			var/mob/living/carbon/human/H = findname(A)
			if(H && H.phonenumber && (src.relations[A] in allowed_relations) )
				src.store_memory("[chaticon(A)]'s phone number is <B>[H.phonenumber]</B>.<BR>")
				if(X && X.phone && H.phone.scard)	X.phone.scard.numbers += replacetext(H.phonenumber,"-","")
				put_hr = 1

		if(put_hr)	src.store_memory("<HR>")

		return
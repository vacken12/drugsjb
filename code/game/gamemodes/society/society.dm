/datum/game_mode/heist
	name = "Heist"
	config_tag = "heist"

/datum/game_mode/heist/announce()
	world << "<HR>"

/datum/game_mode/heist/proc/get_possible_candidates()
	var/list/candidates = list()
	for(var/mob/new_player/P in world)	if (P.client && P.ready)	candidates += P.mind
	return candidates

/datum/game_mode/heist/pre_setup()
	var/list/possible_candidates = get_possible_candidates()
	var/list/special_roles = list("C.P.S. Agent", "B.G.S. Agent", "D.O.S. Agent")

	if(!possible_candidates.len || possible_candidates.len < special_roles.len)	return 0

	for(var/pick in special_roles)
		var/datum/mind/special_mind = pick(possible_candidates)
		special_mind.special_role = pick

		traitors.Add(special_mind)
		clock.end_round_targets.Add(special_mind)
		special_roles.Remove(pick)
		possible_candidates.Remove(special_mind)
		suspects.Add(special_mind.current.name)

	if(!traitors.len)	return 0
	return 1


/datum/game_mode/heist/post_setup()
	..()

	if(suspects.len == 3 && traitors.len >= 3)
		suspects[1] = traitors[1].current.name
		suspects[2] = traitors[2].current.name
		suspects[3] = traitors[3].current.name

	for(var/datum/mind/traitor in traitors)
		var/dat = ""

		switch(traitor.special_role)

			if("C.P.S. Agent")
				dat += "\
<B>You are an agent of the CHERRY POPPING SOCIETY.</B><BR>\
You were created in a holy love ritual to Ame-no-Uzume and born into the <B>CHERRY POPPING SOCIETY</B>, a nationalist group formed by \
officers of the IJA, funded by the Japanese government to <I>supposedly</I> help with dropping national birth rates.<BR><BR>\
Trained by the descendents of Japan's finest, and with technology and arms sourced from the elusive <B>I.T.B.E.</B> you are a deadly foe \
indeed. You were recently issued the orders of <B>seeking out an old government fission warhead in the basement of the school and dismantling \
it</B>. It would bring shame to Japan and your future rule if anyone were to uncover the truth of the <B>F-Go Project</B>.<BR><BR>\
The <B>I.T.B.E.</B> helped uncover two other Operatives in the student body: One working for the <B>B.G.S.</B> and the other working for the \
<B>D.O.S.</B>: The former carries a special tool for dismantling the device, while the latter holds the location of the fission \
device.<BR><BR>\
<B>To complete your objective, you will have to identify the two rival agents and extract their tools by whatever means \
necessary.</B><BR>\
<B><U>A parasite has been hidden up your sleeve to be used on the corpses of the rival agents.</U></B>"
				traitor.current.verbs += /mob/proc/cps_help
				traitor.current.verbs += /mob/proc/cps_extract


			if("B.G.S. Agent")
				dat += "\
<B>You are an agent of the BLACK GOOP SOCIETY.</B><BR>\
You were artificially created and raised by the technocratic <B>BLACK GOOP SOCIETY</B>, a nationalist paramilitary group who has trained you \
from 'birth' into being a capable soldier. Only today, however, have they given you a mission.<BR><BR>\
Intelligence dictates that there's an <B>undetonated fission warhead in the basement of JB High</B>, whose fission core will have to be \
<B>safely extracted and transported back to control</B>.<BR>\
<B><U>The core is unfortunately hidden behind a specialised lock.</U></B><BR><BR>\
The <B>BLACK GOOP SOCIETY</B> has also discovered the presence of two counter-agents; a <B>C.P.S.</B> operative was issued the code to the \
fission lock, while a <B>D.O.S.</B> operative knows the location of the nuclear device.<BR><BR>\
<B>To complete your objective, you will have to identify the two rival agents and extract their tools by whatever means \
necessary.</B><BR>\
<B><U>You have hidden the Memory Extractor in your wallet.</U></B>"
				traitor.current.verbs += /mob/proc/bgs_help
				traitor.current.verbs += /mob/proc/bgs_tongs
				if(ishuman(traitor.current))
					var/mob/living/carbon/human/H = traitor.current
					if(H.wallet)	new/obj/item/weapon/memory_extractor(H.wallet)


			if("D.O.S. Agent")
				dat += "\
<B>You are an agent of the DEEP OCEAN SOCIETY.</B><BR>\
Your father is a high ranking member of the Pan-Asianist uyoku dantai <B>DEEP OCEAN SOCIETY</B> which allowed you enrollment at the \
prestigious JB High. After a life of paramilitary training, it was today that you finally received your orders to \
<B>detonate the fission warhead buried underneath the school.</B><BR><BR>\
Simple enough. You knew not to get attached to this school, and you aren't one for questioning the Clan's will. The only thing standing in \
your way is the <B>two Rival Societies</B>, who have taken fractions of the code required for detonation.<BR><BR>\
<B>To complete your objective, you will have to identify the two rival agents and extract their stolen parts of the code by whatever means \
necessary.</B><BR>\
<B><U>You have hidden the Memory Extractor in your wallet.</U></B>"
				traitor.current.verbs += /mob/proc/dos_help
				traitor.current.verbs += /mob/proc/heist_dig_up
				if(ishuman(traitor.current))
					var/mob/living/carbon/human/H = traitor.current
					if(H.wallet)
						var/obj/item/I = new/obj/item/weapon/memory_extractor(H.wallet)
						if(I)	I.icon_state = "me_DOS"

		traitor.store_memory("[dat]<HR>")
		traitor.current << "[SRED][dat][_S]"
		traitor.current << "[SBLU]<I>(Use the <B>(HELP)</B> Command in the <B>Kokkashugi</B> Tab for tips.)</I>[_S]"

		if(ishuman(traitor.current))
			var/mob/living/carbon/human/H = traitor.current
			H.culprit_points += 10
			for(var/A in stats)	H.stat_alt(A, rand(1,2))



/*****************/
/* Help Commands */
/*****************/

var/list/codes = list(0,1)

/world/New()
	..()
	codes = list(rand(10000,99999),rand(10000,99999))


/*****************/
/* Help Commands */
/*****************/

//CPS Help----------
/mob/proc/cps_help()
	set category = "Kokkashugi"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>C.P.S. AGENT</DIV>Aided by the <B>I.T.B.E.</B> and the government itself, the Clan has given you a mission to \
prevent a forgotten WW2 relic from causing any further problems.<BR><BR>\
Of course, other Clans have other goals, and two agents have also been sent to the school to try and stop you, while you must stop them first.\
<BR><BR>Identify the two rival agents and use \"<B>Extract</B>\" on their corpses to acquire the tools necessary for dismantling the cellar \
warhead.<BR><HR><BR>\
<B>Open any closet to access</B><BR><DIV>THE ARSENAL</DIV><BR><HR>\
<DIV>Night Vision Goggles</DIV>Allows the user to see in the dark,<BR>at the cost of their dexterity.<BR>Must be toggled.<BR><BR>\
<DIV>Knock-Out Pen</DIV>A stealthy writing tool that doubles as an incredibly effective melee weapon.<BR><BR>\
<DIV>Cyanide Tablet</DIV>A pill containing Cyanide.<BR><BR>\
<DIV>Flashbang</DIV>A blinding grenade.<BR>Detonates on a three second timer.<BR><BR>\
<DIV>Silencer</DIV>Can be attached to a pistol to muffle the gunshot.<BR><BR>\
<DIV>Breaching Charge</DIV>An explosive placed on a wall or on the floor.<BR>Detonates on a ten second timer.<BR><BR>\
<DIV>Jerrycan</DIV>Contains liters of flammable gasoline.<BR><BR>\
<DIV>Sake Bottle</DIV>A Sake bottle with a cloth sticking out.<BR>Can be lit with a lighter.<BR><BR>\
<DIV>Zippo Lighter</DIV>An expensive lighter.<BR><BR>\
<DIV>Balaclava</DIV>Hides your hair and face.<BR><BR>\
<DIV>Bear Trap</DIV>A closing trap that clamps down on the leg.<BR>Must be primed first.<BR><BR>\
<DIV>Crowbar</DIV>Can be used to break down locks and barricades.<BR>Doubles as a BLUNT weapon.<BR><BR>\
<HR><DIV>C.P.S. GEAR</DIV><HR><BR>\
<DIV>I.T.B.E. M1911</DIV>A 9mm pistol loaded with seven rounds.<BR><BR>\
<DIV>M1911 Magazine</DIV>A magazine for the I.T.B.E. M1911. Packs seven rounds.<BR><BR>\
<DIV>Blindfold of True Sight</DIV>A strange blindfold that partially blinds the wearer while making all Students and Ghosts visible.<BR><BR>\
<DIV>Control Remote</DIV>Comes with a Control Collar.<BR>Controls whoever is wearing the Collar.<BR>Functions include checking \
vitals, sedating, shocking, a deadman's switch and remote messaging.<BR><B>The Collar can not be removed.</B><BR><BR>\
<DIV>Votary Embryo</DIV>A strange primitive lifeform that changes one's sex when ingested. The process is slow and harrowing.<BR><BR>\
<DIV>Student Physical Health Sheet</DIV>Maps the blood type of every Student as well as their known relationships."

	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=burialhelp;size=500x300")
	usr << 'sound/jbsounds/arsenal4.ogg'



//DOS Help----------
/mob/proc/dos_help()
	set category = "Kokkashugi"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>D.O.S. AGENT</DIV>The Clan has located a deactivated fission warhead in the school's cellar. Your mission is to activate \
it. The Clan, however, has also informed you that this device requires two codes to be activated, which have been seized by two agents of \
rival clans.<BR><BR>\
Identify the two rival agents and use the \"<B>Memory Extractor</B>\" in your wallet on their corpses to acquire the detonation codes.\
<BR><HR><BR>\
<B>Open any closet to access</B><BR><DIV>THE ARSENAL</DIV><BR><HR>\
<DIV>Night Vision Goggles</DIV>Allows the user to see in the dark,<BR>at the cost of their dexterity.<BR>Must be toggled.<BR><BR>\
<DIV>Knock-Out Pen</DIV>A stealthy writing tool that doubles as an incredibly effective melee weapon.<BR><BR>\
<DIV>Cyanide Tablet</DIV>A pill containing Cyanide.<BR><BR>\
<DIV>Flashbang</DIV>A blinding grenade.<BR>Detonates on a three second timer.<BR><BR>\
<DIV>Silencer</DIV>Can be attached to a pistol to muffle the gunshot.<BR><BR>\
<DIV>Breaching Charge</DIV>An explosive placed on a wall or on the floor.<BR>Detonates on a ten second timer.<BR><BR>\
<DIV>Jerrycan</DIV>Contains liters of flammable gasoline.<BR><BR>\
<DIV>Sake Bottle</DIV>A Sake bottle with a cloth sticking out.<BR>Can be lit with a lighter.<BR><BR>\
<DIV>Zippo Lighter</DIV>An expensive lighter.<BR><BR>\
<DIV>Balaclava</DIV>Hides your hair and face.<BR><BR>\
<DIV>Bear Trap</DIV>A closing trap that clamps down on the leg.<BR>Must be primed first.<BR><BR>\
<DIV>Crowbar</DIV>Can be used to break down locks and barricades.<BR>Doubles as a BLUNT weapon.<BR><BR>\
<HR><DIV>D.O.S. GEAR</DIV><HR><BR>\
<DIV>New Nambu m57</DIV>A 9mm pistol loaded with eight rounds.<BR><BR>\
<DIV>m57 Magazine</DIV>A magazine for the New Nambu m57. Packs eight rounds.<BR><BR>\
<DIV>TEK-Suit</DIV>A powerfully armored bodysuit with powerful technological properties.<BR>When used on the <B>Freezer Door</B>, it will \
stay permanently opened.<BR>When used on a <B>Vending Machine</B>, all products will be sold for free.<BR>When used on the <B>surveillance \
monitor</B>, allows for remote viewing of Students.<BR>When used on the <B>Prototype Beam Katana-IV</B>, the blade becomes twice as strong.\
<BR>When used on <B>the meat grinder</B>, allows for destruction of several corpses.<BR>When used on the <B>Instantaneous First Aid Kit</B>, \
the chemicals inside will become lethal.<BR>When used on someone wearing a <B>Control Collar</B>, the collar will be removed.<BR><BR>\
<DIV>Higonokami</DIV>A deadly traditional knife.<BR>Can be pocketed when folded.<BR><BR>\
<DIV>Gas Grenade</DIV>A grenade that continually shoots out toxic fumes with weakening and staggering properties.<BR>\
Detonates on a three second timer.<BR>Burns your hand when detonated.<BR><BR>\
<DIV>Gas Mask</DIV>Hides your identity and prevents you from inhaling harmful gases.<BR><BR>\
<DIV>Cigar</DIV>Looks cooler than a cigarette.<BR>Does not explode.<BR><BR>\
<DIV>Chest Rig</DIV>Worn around the neck. Can carry various medium-sized items, including pistols, magazines, grenades..."


	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=burialhelp;size=500x300")
	usr << 'sound/jbsounds/arsenal4.ogg'




//BGS Help----------
/mob/proc/bgs_help()
	set category = "Kokkashugi"
	set name = "(HELP)"

	usr << browse_rsc('icons/COOL1.gif', "gif.gif")
	var/body = "<DIV>B.G.S. AGENT</DIV>Recent intel has located an old undetonated fission warhead underneath JB High. Your mission is to \
safely extract its fission core, store it inside a specialized fission case, and keep the case on you until daybreak.<BR><BR>\
Unfortunately, the B.G.S is not the only group \
after the warhead; you must also identify two rival agents in the school and use the \"<B>Memory Extractor</B>\" in your wallet on their \
corpses to get the instructions on finding the warhead and bypassing the lock.<BR><BR>\
To extract the fission core, you will need <B>Tongs</B>. These can be retrieved from any desk with the \"<B>Tongs</B>\" command.<BR><HR><BR>\
<B>Open any closet to access</B><BR><DIV>THE ARSENAL</DIV><BR><HR>\
<DIV>Night Vision Goggles</DIV>Allows the user to see in the dark,<BR>at the cost of their dexterity.<BR>Must be toggled.<BR><BR>\
<DIV>Knock-Out Pen</DIV>A stealthy writing tool that doubles as an incredibly effective melee weapon.<BR><BR>\
<DIV>Cyanide Tablet</DIV>A pill containing Cyanide.<BR><BR>\
<DIV>Flashbang</DIV>A blinding grenade.<BR>Detonates on a three second timer.<BR><BR>\
<DIV>Silencer</DIV>Can be attached to a pistol to muffle the gunshot.<BR><BR>\
<DIV>Breaching Charge</DIV>An explosive placed on a wall or on the floor.<BR>Detonates on a ten second timer.<BR><BR>\
<DIV>Jerrycan</DIV>Contains liters of flammable gasoline.<BR><BR>\
<DIV>Sake Bottle</DIV>A Sake bottle with a cloth sticking out.<BR>Can be lit with a lighter.<BR><BR>\
<DIV>Zippo Lighter</DIV>An expensive lighter.<BR><BR>\
<DIV>Balaclava</DIV>Hides your hair and face.<BR><BR>\
<DIV>Bear Trap</DIV>A closing trap that clamps down on the leg.<BR>Must be primed first.<BR><BR>\
<DIV>Crowbar</DIV>Can be used to break down locks and barricades.<BR>Doubles as a BLUNT weapon.<BR><BR>\
<HR><DIV>B.G.S. GEAR</DIV><HR><BR>\
<DIV>SIG Sauer P220</DIV>A 9mm pistol loaded with six rounds.<BR><BR>\
<DIV>SIG Magazine</DIV>A magazine for the SIG Sauer P220. Packs six rounds.<BR><BR>\
<DIV>Listening Kit</DIV>A box containing a Listening Earpiece and five Listening Bugs. Bugs, when activated, pick up everything said near \
them, even when inside objects, which can be heard remotely with the Earpiece in one's ear.<BR>A Listening Bug will automatically be \
activated when placed on a Student.<BR><BR>\
<DIV>Instantaneous First Aid-Kit</DIV>An advanced healing device which introduces universal healing chemicals into the bloodstream.<BR><BR>\
<DIV>Prototype Beam Katana-IV</DIV>A pocketable hilt that transforms into a powerful BLADE.<BR>Unstable technology."


	var/dat = "<HTML><HEAD><STYLE>div{font-size: 16px;font-weight: 500;color:red;}body{font-size:12px;background-color:black;color:silver;\
	font-family:'Courier New',monospace;background:url(\'gif.gif\')}</STYLE></HEAD><BODY><CENTER>[body]</BODY></HTML>"
	usr << browse(dat, "window=burialhelp;size=500x300")
	usr << 'sound/jbsounds/arsenal4.ogg'



/******************/
/* Nuclear Device */
/******************/



/obj/machinery/nuke
	name = "Nuclear Fission Warhead"
	icon = 'icons/obj/JB_nuke.dmi'
	icon_state = "nuke"
	desc = "This thing's been hiding for decades, but it looks like this game of hide and seek is coming to a close."
	density = 1.0
	anchored = 0.0
	var/passwords = 0.0
	var/fission_core = 1.0
	var/dos_state = 0.0
	var/tildeath = 150.0

/obj/machinery/nuke/attack_hand(var/mob/user)
	if(user.mind && user.mind.special_role == "C.P.S. Agent")
		if(src.icon_state == "nuke_CPS_4")	user << "[SMAG]Nothing like a job well done![_S]"
		else								user << "[SMAG]I need to dismantle [chaticon(src)] with <B>the deCom tool</B>.[_S]"
		return

	user.friendly_approach(src)

	switch(src.icon_state)
		if("nuke_CPS_0","nuke_CPS_1","nuke_CPS_2","nuke_CPS_3","nuke_CPS_4")
			user << "[SMAG]This looks broken.[_S]"
			return

	if(!passwords)
		src.visible_message("\icon[src] [SBLU]<B>PLEASE INSERT PASSCODE-001</B>[_S]")
		playsound(src.loc, 'sound/jbsounds/arsenal3.ogg', 80)

		var/p1 = input(user,"PLEASE INSERT PASSCODE-001",uppertext(name),null) as null|num

		if(!user || !src)	return
		if(user.stat || user.blinded || user.stat || get_dist(src, user) > 1)	return

		if(p1 == codes[1])
			user << "\icon[src] [SGRN]<B>ACCESS GRANTED</B>[_S]"
			playsound(src.loc, 'sound/jbsounds/arsenal1.ogg', 80)
			src.passwords = 1
		else
			user << "\icon[src] [SRED]<B>ACCESS DENIED</B>[_S]"
			playsound(src.loc, 'sound/jbsounds/arsenal2.ogg', 80)

	else if(passwords == 1)
		src.visible_message("\icon[src] [SBLU]<B>PLEASE INSERT PASSCODE-002</B>[_S]")
		playsound(src.loc, 'sound/jbsounds/arsenal3.ogg', 80)

		var/p2 = input(user,"PLEASE INSERT PASSCODE-002",uppertext(name),null) as null|num

		if(!user || !src)	return
		if(user.stat || user.blinded || user.stat || get_dist(src, user) > 1)	return

		if(p2 == codes[2])
			user << "\icon[src] [SGRN]<B>ACCESS GRANTED</B>[_S]"
			user << "\icon[src] <B>SAFETY DISENGAGED</B>"
			playsound(src.loc, 'sound/jbsounds/arsenal1.ogg', 80)
			src.passwords = 2
		else
			user << "\icon[src] [SRED]<B>ACCESS DENIED</B>[_S]"
			user << "\icon[src] [SRED]<B>REVERTING SAFETY STATE</B>[_S]"
			playsound(src.loc, 'sound/jbsounds/arsenal2.ogg', 80)
			src.passwords = 0

	else if(passwords == 2)
		if(user.mind && user.mind.special_role == "B.G.S. Agent")
			playsound(src.loc, 'sound/jbsounds/arsenal2.ogg', 80)
			if(src.icon_state == "nuke")
				src.icon_state = "nuke_BGS_[!src.fission_core]"
				user << "[SBLU]You open the [chaticon(src)].[_S]"
				if(src.icon_state == "nuke_BGS_0")	user << "[SGRN]To extract <B>the fission core</B>, use your <B>tongs</B>.[_S]"
			else
				src.icon_state = "nuke"
				user << "[SBLU]You close the [chaticon(src)].[_S]"
			return
		else if(user.mind && user.mind.special_role == "D.O.S. Agent")
			if(src.icon_state == "nuke")
				var/message = ""
				var/new_state = null
				var/sound = null
				var/wait = 50

				switch(dos_state)
					if(0)
						message = "[SBLU]<I>You hurriedly punch in the nuclear authentication code...</I>[_S]"
						sound = "phone_typing"
						wait = 60
						new_state = 1

					if(1)
						message = "<pre>WELCOME: F-GO PROJECT V.1.1.</pre>"
						sound = 'sound/jbsounds/phone_beep_bad.ogg'
						wait = 30
						new_state = 2

					if(2)
						message = "<pre>	Running counter occupational test protocol #1185:</pre>"
						sound = 'sound/jbsounds/phone_beep_bad.ogg'
						wait = 60
						new_state = 3

					if(3)
						message = "<pre>		<B>FINAL SOLUTION</B></pre>"
						sound = 'sound/jbsounds/phone_beep_good.ogg'
						wait = 30
						new_state = 4

					if(4)
						message = "<pre>	Disable safeties? (YES/NO)</pre>"
						sound = 'sound/jbsounds/phone_beep_bad.ogg'
						new_state = 5

					if(5)
						message = "<pre>		<B>YES</B></pre>"
						sound = 'sound/jbsounds/phone_beep_good.ogg'
						wait = 20
						new_state = 6

					if(6)
						message = "<pre><B><I>7</I></B></pre>"
						sound = 'sound/jbsounds/greynoise_kuro.ogg'
						wait = 20
						new_state = 7

					if(7)
						message = "<pre>	Disabling test environment...</pre>"
						sound = 'sound/jbsounds/phone_beep_good.ogg'
						wait = 80
						new_state = 8

					if(8)
						message = "<pre>	Are you sure you want to destroy the world? (YES/NO)</pre>"
						sound = 'sound/jbsounds/phone_beep_bad.ogg'
						new_state = 9

					if(9)
						message = "<pre>		<B>YES</B></pre>"
						sound = 'sound/jbsounds/phone_beep_good.ogg'
						wait = 20
						new_state = 10

					if(10)
						message = "[SMAG]...[_S]"
						sound = "phone_typing"
						wait = 30
						new_state = 11

					if(11)
						message = "[SMAG]...[_S]"
						sound = "phone_typing"
						wait = 30
						new_state = 12

					if(12)
						message = "[SMAG]...[_S]"
						sound = "phone_typing"
						wait = 30
						new_state = 13

					if(13)
						message = "[SGRE]<I>I've been watching your progress with great interest!</I>[_S]"
						sound = 'sound/jbsounds/greynoise_husk.ogg'
						wait = 60
						new_state = 14

					if(14)
						message = "[SMAG]Who is this?[_S]"
						new_state = 15

					if(15)
						message = "<pre><B><I>4</I></B></pre>"
						sound = 'sound/jbsounds/greynoise_kuro.ogg'
						wait = 20
						new_state = 16

					if(16)
						message = "[SGRE]<I>Not anybody you'd know.</I>[_S]"
						wait = 50
						new_state = 17

					if(17)
						message = "[SGRE]<I>This device wasn't built for Uncle Sam after all.</I>[_S]"
						wait = 60
						new_state = 18

					if(18)
						message = "<pre><B><I>2</I></B></pre>"
						sound = 'sound/jbsounds/greynoise_kuro.ogg'
						wait = 20
						new_state = 19

					if(19)
						message = "[SMAG]Are we speaking right now?[_S]"
						wait = 30
						new_state = 20

					if(20)
						message = "[SGRE]<I>Just shut it off.</I>[_S]"
						wait = 60
						new_state = 21

					if(21)
						message = "[SMAG]You said I'd become one of them, is that you?[_S]"
						new_state = 22

					if(22)
						message = "<pre><B><I>7</I></B></pre>"
						sound = 'sound/jbsounds/greynoise_kuro.ogg'
						wait = 20
						new_state = 23

					if(23)
						message = "[SGRE]<I>No, I'm just a bomb. I won't make any of this clear.</I>[_S]"
						wait = 60
						new_state = 24

					if(24)
						message = "[SMAG]I'd like to see you again.[_S]"
						new_state = 25

					if(25)
						message = "[SGRE]<I>Go back to the beginning, the equal pair should make sense now.</I>[_S]"
						wait = 70
						new_state = 26

					if(26)
						message = "[SGRE]<I>The second twins and their two friends are distracting, aren't they?</I>[_S]"
						wait = 70
						new_state = 27

					if(27)
						message = "[SGRE]<I>Block them out.</I>[_S]"
						new_state = 28

					if(28)
						message = "[SGRE]<I>The meaning? It's about where you'll end up.</I>[_S]"
						new_state = 29

					if(29)
						message = "[SGRE]<I>Hello, I'm speaking to both of you now.</I>[_S]"
						new_state = 30

					if(30)
						message = "[SGRE]<I>Not you, not this piece, but you, your people. Both pieces.</I>[_S]"
						wait = 60
						new_state = 31

					if(31)
						message = "[SGRE]<I>Not all of them, we can't bring everyone.</I>[_S]"
						wait = 60
						new_state = 32

					if(32)
						message = "[SGRE]<I>The elevator's reached the bottom floor now.</I>[_S]"
						wait = 60
						new_state = 33

					if(33)
						message = "[SMAG]...[_S]"
						new_state = 34
						src.detonate()

				if(message && isnum(new_state))
					user << message
					if(sound)	playsound(user.loc, sound, 50)
					if(!do_after(user, wait))	return
					src.dos_state = new_state
					if(src && user && in_range(src,user) && src.dos_state != 34)	src.attack_hand(user)

			else if(src.icon_state == "nuke_DOS")
				user << "[SMAG]Nothing like a job well done![_S]"
			else
				user << "[SMAG]...Looks like I lost.[_S]"
		else
			if(src.icon_state == "nuke_DOS")
				user << "[SBLU]<I>You begin rapidly mashing buttons on the keypad...</I>[_S]"
				playsound(user.loc, "typing", 50)
				if(!do_after(user, 100))	return
				user << "<pre>	Cancel counter measure protocol? (YES/NO)</pre>"
				if(!do_after(user, 55))	return
				user << "<pre>		<B>YES</B></pre>"
				if(!do_after(user, 45))	return
				for(var/mob/M in world)
					if(istype(M,/mob/new_player))	continue
					if(M == user)	M << "[SGRN]<I>You have successfully disarmed the foreboding device!</I>[_S]"
					else			M << "<pre style='font-size:12px;'><B>ATTENTION: PAYLOAD TEMPORARILY DISENGAGED.<BR>\
PLEASE DISPOSE OF IMMEDIATELY.</B></pre>"
					M << 'sound/jbsounds/announcement.ogg'
				src.icon_state = "nuke"
				src.dos_state = 0.0
				machines.Remove(src)
			else
				user << "[SMAG]I have no idea how to work this thing![_S]"
			return
	..()


/obj/machinery/nuke/examine()
	..()
	if(src.icon_state == "nuke_DOS")
		usr << "[SRED]<I>DETONATION IN T-00-0[floor((tildeath*1.2)/60)]:[((tildeath*1.2)%60) < 10 ? "0" : ""][(tildeath*1.2)%60]</I>[_S]"


/obj/machinery/nuke/proc/detonate()
	src.icon_state = "nuke_DOS"
	var/A = ""
	if(src.loc && isarea(src.loc.loc))	A = uppertext(src.loc.loc.name)
	for(var/mob/M in world)
		if(istype(M,/mob/new_player))	continue
		if(M.mind && M.mind.special_role == "D.O.S. Agent")
			M << "<pre><B>Payload successfully activated.<BR>Please evacuate to the Final Shelter.<BR>\
Detonation in T-00-0[floor((tildeath*1.2)/60)]-[((tildeath*1.2)%60) < 10 ? "0" : ""][(tildeath*1.2)%60].</B></pre>"
		else
			M << "<pre style='font-size:12px;'><B>WARNING: ON-SIGHT PAYLOAD DETONATION IMMINENT IN [A].<BR>\
DETONATION IN T-00-0[floor((tildeath*1.2)/60)]-[((tildeath*1.2)%60) < 10 ? "0" : ""][(tildeath*1.2)%60].</B></pre>"
		M << 'sound/jbsounds/nukealarm.ogg'
	machines.Add(src)


/obj/machinery/nuke/process()
	if(src.icon_state == "nuke_DOS")
		tildeath--
		if(tildeath % 5 == 0)	playsound(src.loc, 'sound/jbsounds/kumakuro_beep.ogg', 100)

		if((tildeath == 25 || tildeath == 5) && (src.loc && isarea(src.loc.loc)) )
			var/A = uppertext(src.loc.loc.name)
			world << "<pre style='font-size:12px;'><B><I>ATTENTION: REMAINING TIME FOR PAYLOAD DETONATION IN [A]: \
			T-00-00-[tildeath*1.2].</I></B></pre>"
			world << 'sound/jbsounds/nukealarm.ogg'

		if(!tildeath)
			world << 'sound/jbsounds/heist_explosion.ogg'
			if(ticker && ticker.mode)	ticker.mode.heist_dos_win = 1.0
			machines.Remove(src)
			if(clock)	clock.end_round = 1


/obj/machinery/nuke/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(istype(W, /obj/item/weapon/wrench))
		if(user.mind && user.mind.special_role != "C.P.S. Agent")
			user << "[SMAG]I have no idea how to work these things![_S]"
			return

		for(var/datum/mind/M in ticker.minds)
			if( (M.special_role == "B.G.S. Agent" || M.special_role == "D.O.S. Agent") && M.current && M.current.stat != 2)
				user << "[SMAG]I should take care of the other[_S] [SRED]<B>agents</B>[_S] [SMAG]first.[_S]"
				return

		var/message  = ""
		var/message2 = ""
		var/new_ic   = ""
		var/sound    = ""

		switch(src.icon_state)
			if("nuke_DOS","nuke_BGS_1")
				user << "[SMAG]...Looks like I lost.[_S]"
				return

			if("nuke_CPS_4")
				user << "[SMAG]Nothing like a job well done![_S]"
				return

			if("nuke")
				message  = "You begin unscrewing the nose of the bomb..."
				message2 = "You safely remove the red tip from the bomb."
				new_ic   = "nuke_CPS_0"
				sound    = 'sound/jbsounds/mood_shy.ogg'

			if("nuke_CPS_0")
				message  = "You work your way down the shaft..."
				message2 = "You manage to get off the tail."
				new_ic   = "nuke_CPS_1"
				sound    = 'sound/jbsounds/drop_flesh.ogg'

			if("nuke_CPS_1")
				message  = "First the red, then the blue... no... First the... wait..."
				message2 = "You cautiously cut the wires."
				new_ic   = "nuke_CPS_2"
				sound    = 'sound/jbsounds/scissors_cut.ogg'

			if("nuke_CPS_2")
				message  = "You pull aside the heavy panel..."
				message2 = "You penetrate the internals."
				new_ic   = "nuke_CPS_3"
				sound    = 'sound/jbsounds/mood_shy.ogg'

			if("nuke_CPS_3")
				message  = "<B>You introduce your hand into the deep</B>..."
				message2 = "You successfully sterilize the payload!!!"
				new_ic   = "nuke_CPS_4"
				sound    = "fuck"

		if(message && message2)
			user << "[SBLU]<I>[message]</I>[_S]"
			if(sound)	playsound(user.loc, sound, 50)
			if(!do_after(user, 300))	return
			user << "[SGRN]<B>[message2]</B>[_S]"
			if(new_ic)	src.icon_state = new_ic
			if(src.icon_state == "nuke_CPS_4")	playsound(user.loc, "fuck", 50)
			if(src && W && user && user.equipped() == W && in_range(src,user))	src.attackby(W, user)
		return

	else if(istype(W, /obj/item/weapon/tongs))
		if(user.mind && user.mind.special_role != "B.G.S. Agent")
			user << "[SMAG]I have no idea how to work these things![_S]"
			return

		for(var/datum/mind/M in ticker.minds)
			if( (M.special_role == "C.P.S. Agent" || M.special_role == "D.O.S. Agent") && M.current && M.current.stat != 2)
				user << "[SMAG]I should take care of the other[_S] [SRED]<B>agents</B>[_S] [SMAG]first.[_S]"
				return

		switch(src.icon_state)
			if("nuke_CPS_0","nuke_CPS_1","nuke_CPS_2","nuke_CPS_3","nuke_CPS_4","nuke_DOS")	user << "[SMAG]...Looks like I lost.[_S]"

			if("nuke")	user << "[SMAG]I need to open the [chaticon(src)] first.[_S]"

			if("nuke_BGS_1")
				W.icon_state = "tongs0"
				src.icon_state = "nuke_BGS_0"
				src.fission_core = 1.0
				playsound(src.loc, 'sound/jbsounds/memoryextract.ogg', 50)
				user << "[SRED]You put <B>the fission core</B> back in the [chaticon(src)].[_S]"
				user << "[SMAG]I better get it back before the Clan gets mad...[_S]"

			if("nuke_BGS_0")
				W.icon_state = "tongs1"
				src.icon_state = "nuke_BGS_1"
				src.fission_core = 0.0
				playsound(src.loc, 'sound/jbsounds/memoryextract.ogg', 50)
				user << "[SGRN]You extract <B>the fission core</B> with your [chaticon(W)]![_S]"
				user << "[SMAG]Now I need to put it inside <B>the fission case</B> and keep that on me until the gates are open![_S]"
		return
	..()

/*****************/
/* Misc Commands */
/*****************/



//Dig Up Nuke-----------
/mob/proc/heist_dig_up()
	set category = "Kokkashugi"
	set name = "+ Locate Warhead +"

	if(!ishuman(usr) || !usr.mind || !isturf(usr.loc) || usr.stat || !usr.client || usr.stat || usr.lying || usr.stunned || usr.blinded)
		return

	var/mob/living/carbon/human/H = usr
	var/obj/machinery/nuke/N = locate(/obj/machinery/nuke) in world

	if(N)
		if(N.z != H.z)
			H << "[SMAG]The [chaticon(N)] is not on this floor.[_S]"
			return

		var/list/L = alist(NORTH="north", SOUTH="south", EAST="east", WEST="west", NORTHEAST="northeast", NORTHWEST="northwest", \
SOUTHEAST="southeast", SOUTHWEST="southwest")
		var/D = get_dir(H, N)

		H << "[SMAG]The [chaticon(N)] is <B>[L[D]]</B> of here.[_S]"
	else
		if(usr.z != 1)
			usr << "[SMAG]I should go down to the <B>Cellar</B> first.[_S]"
			return

		var/bgs_alive = 0.0
		var/dos_alive = 0.0
		var/cps_alive = 0.0

		for(var/datum/mind/M in ticker.minds)
			if(M.current && M.current.stat == 2)			continue
			else if(M.special_role == "B.G.S. Agent")		bgs_alive = 1.0
			else if(M.special_role == "D.O.S. Agent")	dos_alive = 1.0
			else if(M.special_role == "C.P.S. Agent")	cps_alive = 1.0


		if( (H.mind.special_role == "B.G.S. Agent" && dos_alive && cps_alive) || \
			(H.mind.special_role == "D.O.S. Agent" && bgs_alive && cps_alive) || \
			(H.mind.special_role == "C.P.S. Agent" && dos_alive && bgs_alive) )
			H << "[SMAG]I should take care of the other[_S] [SRED]<B>agents</B>[_S] [SMAG]first.[_S]"
			return


		if(H.loc && H.loc.icon_state == "AH_F9")
			playsound(H.loc, 'sound/jbsounds/drop_clothes.ogg', 50)
			H.visible_message("[chaticon(H)] searches around [chaticon(H.loc)].",\
"[SMAG]I believe the warhead was buried somewhere around here...[_S]")
			if(!do_after(H, 70))	return
			playsound(H.loc, 'sound/jbsounds/drop_clothes.ogg', 50)
			H.visible_message("[chaticon(H)] finds an oddly colored hatch on the floor.",\
"[SMAG]Aha, there's a hatch right here![_S]")
			if(!do_after(H, 30))	return
			playsound(H.loc, 'sound/jbsounds/drop_clothes.ogg', 50)
			H.visible_message("[chaticon(H)] begins moving the hatch...",\
"[SMAG]Let me try moving it...[_S]")
			if(!do_after(H, 50))	return

			var/obj/M = locate(/obj/machinery/nuke) in world
			if(M)
				playsound(H.loc, 'sound/jbsounds/progbar_x.ogg', 50)
				H.visible_message("[chaticon(H)] reveals an empty compartment underneath the hatch.",\
"[SRED]<B><I>You found nothing underneath.</I></B>[_S]")
			else
				playsound(H.loc, 'sound/jbsounds/arsenal4.ogg', 50)
				M = new/obj/machinery/nuke(H.loc)
				H.visible_message("[chaticon(H)] unearths a [chaticon(M)].",\
"[SRED]<B><I>You found the [chaticon(M)].</I></B>[_S]")
		else
			H << "[SMAG]I should go deeper into the <B>Cellar</B>.[_S]"



//BGS Tongs----------
/mob/proc/bgs_tongs()
	set category = "Kokkashugi"
	set name = "Find Tongs"

	if(!ishuman(usr) || !isturf(usr.loc) || usr.stat || !usr.client || usr.stat || usr.lying || usr.stunned || usr.blinded)	return
	var/mob/living/carbon/human/H = usr
	var/obj/container/classdesk/CD = locate(/obj/container/classdesk) in H.loc

	if(CD)
		if(CD.contents.len >= 6)
			H << "[SMAG]No, it must've been another <B>desk</B>...[_S]"
			return
		new/obj/item/weapon/tongs(CD)
		new/obj/item/weapon/fissioncase(CD)
		CD.show_to(H)
		H << "[SMAG]Aha! This desk is where I put my <B>tongs</B>![_S]"
		H.verbs -= /mob/proc/bgs_tongs
	else	H << "[SMAG]I must've left my <B>tongs</B> in a <B>desk</B>...[_S]"


//CPS Wrench----------
/mob/proc/cps_wrench()
	set category = "Kokkashugi"
	set name = "Find DeCom Tool"

	if(!ishuman(usr) || !isturf(usr.loc) || usr.stat || !usr.client || usr.stat || usr.lying || usr.stunned || usr.blinded)	return
	var/mob/living/carbon/human/H = usr
	var/obj/container/classdesk/CD = locate(/obj/container/classdesk) in H.loc

	if(CD)
		if(CD.contents.len >= 7)
			H << "[SMAG]No, it must've been another <B>desk</B>...[_S]"
			return
		new/obj/item/weapon/wrench(CD)
		CD.show_to(H)
		H << "[SMAG]Aha! So it was this desk![_S]"
		H.verbs -= /mob/proc/cps_wrench
	else	H << "[SMAG]The <B>deCom Tool</B> was left in a <B>desk</B>. I need to retrieve it to dismantle the <B>nuclear device</B>.[_S]"


/mob/proc/cps_extract(mob/t as mob in oview(1))
	set category = "Kokkashugi"
	set name = "- Extract -"

	if(!ishuman(usr) || !ishuman(t) || t == usr || usr.stat || !usr.client || usr.stat || usr.lying || usr.stunned || usr.blinded)	return

	var/mob/living/carbon/human/H = usr
	var/mob/living/carbon/human/T = t

	if(T.stat != 2)
		H << "[SMAG][chaticon(T)] must be dead before I can do this.[_S]"
		return

	playsound(src.loc, 'sound/jbsounds/drop_flesh.ogg', 80)
	H.visible_message("[SRED][chaticon(H)] sneaks a <I>strange parasite</I> into [chaticon(T)]..?![_S]",\
	"[SBLU]You sneak a parasite into [chaticon(T)]'s corpse.[_S]")
	if(!do_mob(H, T, 50))	return
	playsound(src.loc, "rustle", 80)
	H.visible_message("[SRED]Something seems to wriggle inside [chaticon(T)]'s veins..?!",\
	"[SBLU][chaticon(T)]'s veins begin pulsating with the parasite.[_S]")
	if(!do_mob(H, T, 50))	return
	playsound(src.loc, "rustle", 20)
	H << "[SBLU]After a while, the parasite stops.[_S]"
	if(!do_mob(H, T, 50))	return
	playsound(src.loc, 'sound/jbsounds/drop_flesh.ogg', 80)
	H.visible_message("[SRED]A <I>strange parasite</I> jumps out of [chaticon(T)] and onto [chaticon(H)]'s hand..?![_S]",\
	"[SBLU]The parasite returns to your hand, communicating what information it retrieved...[_S]")
	if(!do_mob(H, T, 50))	return

	H << 'sound/jbsounds/arsenal4.ogg'
	if(T && H && T.mind && T.mind.special_role == "D.O.S. Agent")
		H << "[SMAG][chaticon(T)] seemed to be the <B>Deep Ocean Society</B> agent. That's one down. Now I know how to[_S] \
<B>Locate the Warhead</B>[SMAG].[_S][_S]"
		if(!(locate(/mob/proc/heist_dig_up) in H.verbs))	H.verbs += /mob/proc/heist_dig_up


		if(T.culprit_points)
			H.culprit_points += T.culprit_points
			H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
			T.culprit_points = 0

	else if(T && H && T.mind && T.mind.special_role == "B.G.S. Agent")
		H << "[SMAG][chaticon(T)] seemed to be the <B>Black Goop Society</B> agent. That's one down. [capitalize(he(T))] snuck the deCom tool \
for dismantling the nuclear warhead into a desk in one of the classrooms. It shouldn't be too hard to find.[_S]"
		H.verbs += /mob/proc/cps_wrench

		if(T.culprit_points)
			H.culprit_points += T.culprit_points
			H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
			T.culprit_points = 0

	else if(T && H)
		H << "[SMAG][chaticon(T)] wasn't anyone important. All I retrieved were embarassing secrets that don't matter now that [he(T)]'s \
dead.[_S]"


/******************/
/* Clothing Items */
/******************/


//Cigar--------------------------------
/obj/item/clothing/mask/cigarette/cigar
	name = "cigar"
	icon_state = "cigaroff"
	desc = "For chewing, not inhaling."
	w_class = 2.0

/obj/item/clothing/mask/cigarette/cigar/ignite(mob/user)
	if(!src.lit)
		src.lit = 1
		src.icon_state = "cigaron"
		playsound(get_turf(src),'sound/jbsounds/lighter_cigarette.ogg', rand(25,50), 1)
		return 1
	return

/obj/item/clothing/mask/cigarette/cigar/put_out(mob/user as mob, var/step=0)
	return


//Ski Mask---------------------
/obj/item/clothing/mask/noh/ski
	name = "ski mask"
	icon_state = "ski0"
	item_state = "ski"
	desc = "Out of season, out of place."
	w_class = 2.0

/obj/item/clothing/mask/noh/ski/New()
	..()
	src.icon_state = "ski[pick(0,1)]"


//Gas Mask---------------------
/obj/item/clothing/mask/noh/gas
	name = "gas mask"
	icon_state = "gas"
	item_state = "gas"
	desc = "Now how are you supposed to smell the roses?"
	w_class = 3.0

/obj/item/clothing/mask/noh/gas/New()
	..()
	src.icon_state = "gas"


//Blindfold of True Sight-----------
/obj/item/clothing/glasses/truesight
	name = "blindfold"
	icon_state = "blindfold"
	desc = "Total sight deprivation can supposedly activate dormant Primal senses."
	w_class = 2.0



//TEK-Suit--------------------
obj/item/clothing/suit/teksuit
	name = "D.O.S. TEK-suit"
	icon_state = "teksuit"
	item_state = "blackturtleneck"
	desc = "A powerful prototype suit designed from stolen B.G.S. blueprints."

	covered_body_parts = list("chest","groin","l_arm","r_arm","l_leg","r_arm","l_hand","r_hand","l_foot","r_foot")
	armor_rating = 3.0
	max_dmg_redu = 5.0


//Night Vision Goggles--------
/obj/item/clothing/glasses/nvg
	name = "night vision goggles"
	icon_state = "nvg0"
	item_state = "nvg"
	desc = "Captures all the bits you would miss in the dark."
	w_class = 3.0
	removable = 0

/obj/item/clothing/glasses/nvg/attack_self(mob/user as mob)
	user << "[SMAG]I should figure out another way to use this. Maybe I should wear it first.[_S]"

/obj/item/clothing/glasses/nvg/verb/Toggle_NV()
	if(!ishuman(usr) || usr.stat || usr.paralysis || usr.stunned || !usr.client)	return
	var/mob/living/carbon/human/H = usr

	H << sound('sound/jbsounds/parasite_thermal.ogg', volume=65)
	if(src.icon_state == "nvg0")
		if(H.flash)	flick("nvg_anim", H.flash)
		src.icon_state = "nvg1"
		H.stat_alt("HEC", -3)
		H << "<B>Night vision [SGRN]ON[_S].</B>"
	else
		if(H.flash)	flick("nvg_off", H.flash)
		src.icon_state = "nvg0"
		H.stat_alt("HEC", 3)
		H << "<B>Night vision [SRED]OFF[_S].</B>"

/obj/item/clothing/glasses/nvg/can_remove(mob/user as mob)
	if(ishuman(user) && src.icon_state == "nvg1")
		user << "[SMAG]I need to turn [chaticon(src)] off first.[_S]"
		return 0
	return 1
	..()


//Chest Rig----------------------
/obj/item/weapon/storage/chestrig
	name = "chest rig"
	icon = 'icons/obj/JB_clothes.dmi'
	icon_state = "chestrig"
	item_state = "chestrig"
	desc = "Fits all your equipment and apparel inside, sharing the same dimensional properties as JB High's architecture."
	w_class = 4.0
	can_hold = list("/obj/item/clothing/glasses","/obj/item/clothing/mask","/obj/item/weapon/magazine","/obj/item/weapon/silencer",\
"/obj/item/weapon/molotov","/obj/item/weapon/twohanded/crowbar","/obj/item/weapon/higonokami","/obj/item/weapon/gun/itbegun",\
"/obj/item/weapon/flashbang","/obj/item/weapon/gasgrenade","/obj/item/weapon/bcharge","/obj/item/weapon/beartrap")
	slot_flags = SLOT_NECK

/obj/item/weapon/storage/chestrig/MouseDrop(obj/over_object as obj)
	if (ishuman(usr))
		var/mob/living/carbon/human/M = usr
		if (!istype(over_object, /obj/screen))	return ..()
		if (!M.restrained() && !M.stat && src.loc == M)
			if (over_object.name == "Holding (Right)" && !M.r_hand)
				M.u_equip(src)
				M.r_hand = src
			else if (over_object.name == "Holding (Left)" && !M.l_hand)
				M.u_equip(src)
				M.l_hand = src
			else return
			playsound(src.loc, "rustle", 50, 0, -5)
			M.update_clothing()
			return
		if(over_object == usr && in_range(src, usr) || usr.contents.Find(src))
			if (usr.s_active)	usr.s_active.close(usr)
			src.show_to(usr)
			return
	return



/************/
/* Firearms */
/************/



//SIG Sauer P220----------------
/obj/item/weapon/gun/itbegun/sig
	name = "SIG Sauer P220"
	icon_state = "sig0"
	state = "sig"
	desc = "A 9mm pistol."

/obj/item/weapon/gun/itbegun/sig/New()
	src.mag = new/obj/item/weapon/magazine/sig(src)
	..()

//New Nambu M57-------------------
/obj/item/weapon/gun/itbegun/nambu
	name = "New Nambu M57"
	icon_state = "nambu0"
	state = "nambu"
	desc = "A 9mm pistol."

/obj/item/weapon/gun/itbegun/nambu/New()
	src.mag = new/obj/item/weapon/magazine/nambu(src)
	..()


//Normal Bullet---------
/obj/beam/a_laser/bullet
	name = "bullet"
	icon_state = "bullet"
	var/damage_a = 65
	var/damage_b = 95

/obj/beam/a_laser/bullet/Bump(atom/A as mob|obj|turf|area)
	if(ishuman(A) && src)
		var/mob/living/carbon/human/H = A

		var/damage = rand(damage_a,damage_b) / (H.get_stat("HT")/rand(9,11))
		var/dam_zone = ran_zone(src.target_limb)
		if (H.organs[dam_zone])
			var/datum/organ/external/affecting = H.organs[dam_zone]
			if (affecting.take_damage(damage, 0))
				H.UpdateDamageIcon()
				affecting.bleed(rand(floor(damage_a/10),floor(damage_b/5)))
			else									H.UpdateDamage()
		H.updatehealth()

	if(ishuman(A))			playsound(A.loc, pick('sound/jbsounds/bullet_human.ogg','sound/jbsounds/bullet_human2.ogg'), 100)
	else if(isturf(A))		playsound(A, 'sound/jbsounds/bullet_turf.ogg', 90)

	del(src)

/obj/beam/a_laser/bullet/silver
	name = "silver bullet"
	icon_state = "silver_bullet"
	damage_a = 15
	damage_b = 30

/obj/beam/a_laser/bullet/silver/Bump(atom/A as mob|obj|turf|area)
	if(ishuman(A) && src)
		var/mob/living/carbon/human/H = A

		if (istype(H.wear_suit,/obj/item/clothing/suit/vamp) || istype(H.w_uniform,/obj/item/clothing/under/vampire) ||\
		istype(H.trousers,/obj/item/clothing/bottom/vampire) || istype(H.head,/obj/item/clothing/head/vampribbon))
			H.visible_message("The [src.name] dissappears as it hits [SBLU]<I>[chaticon(H)]!</I>[_S]")
			playsound(H.loc, 'sound/jbsounds/vampire_evade.ogg', 85)
			del(src)
			return

			if (H.mind && H.mind.special_role == "Dead Apostle")
				src.damage_a += rand(6,12)
				src.damage_b += rand(6,12)
				H.stunned += 2
				H.emote("scream")
				playsound(src.loc, 'sound/jbsounds/vampire_scream.ogg', 60, 0)

			if (H.mind && H.mind.special_role == "Ghoul")
				src.damage_a += 60
				src.damage_b += 75
	..()


//Magazine---------------
/obj/item/weapon/magazine
	name = "magazine"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "mag"
	desc = "Comes with seven bullets."
	item_state = "mag"
	w_class = 3.0
	var/bullets = 7.0
	var/max_bullets = 7.0
	var/bullet_type = /obj/beam/a_laser/bullet
	var/casing_type = /obj/item/weapon/ammo_casing
	var/bullet_name = "bullet"

/obj/item/weapon/magazine/examine()
	..()
	usr << "<I>[bullets == 0 ? "No" : bullets] [bullet_name][bullets == 1 ? "" : "s"] left.</I>"


//Nambu Magazine---------------
/obj/item/weapon/magazine/nambu
	icon_state = "mag_nambu"
	desc = "An 8 round magazine for the New Nambu M57."
	bullets = 8.0
	max_bullets = 8.0


//Nambu Magazine-------------
/obj/item/weapon/magazine/sig
	icon_state = "mag_sig"
	desc = "A 6 round magazine for the Sig Sauer P220."
	bullets = 6.0
	max_bullets = 6.0


//Silver Bullet Magazine--------
/obj/item/weapon/magazine/silver
	name = "silver bullet magazine"
	desc = "Loaded up with rubber bullets coated in silver."
	bullets = 15.0
	max_bullets = 15.0
	bullet_type = /obj/beam/a_laser/bullet/silver
	casing_type = /obj/item/weapon/ammo_casing/silver
	bullet_name = "silver bullet"


//Ammo Casing Decoration----
/obj/item/weapon/ammo_casing
	name = "ammo casing"
	desc = "Keep it as a memento."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "ammocasing"
	w_class = 1.0

	New()
		..()
		dir = pick(cardinal)
		set_pix_x_y(rand(-10,10), rand(-10,10))


//Silver Bullet Ammo Casing----------------------------------
/obj/item/weapon/ammo_casing/silver/icon_state="silvercasing"


//Silencer
/obj/item/weapon/silencer
	name = "silencer"
	desc = "A firearm sound suppressor with two holes that accept long cylinders."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "silencer0"
	w_class = 2.0

	New()
		..()
		icon_state = "silencer[pick(0,1)]"


/***********/
/* Weapons */
/***********/



//Crowbar-------------------------
/obj/item/weapon/twohanded/crowbar
	name = "crowbar"
	desc = "You don't mean to pry."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "crowbar"
	w_class = 4.0
	hitsound = list('sound/jbsounds/drop_crowbar.ogg','sound/jbsounds/crowbar1.ogg')
	dropsound = list('sound/jbsounds/drop_crowbar.ogg')

	attack_type = "BLUNT"
	force = 6.0
	force_unwielded   = 6.0
	force_wielded     = 8.0
	throwforce = 10


//Higonokami---------------
/obj/item/weapon/higonokami
	name = "higonokami"
	desc = "Way better than the rockabilly butter knives in the basement."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "higonokami0"
	var/state = 0.0
	w_class = 1
	hitsound = list('sound/jbsounds/blade1.ogg','sound/jbsounds/blade3.ogg','sound/jbsounds/blade4.ogg')
	dropsound = list('sound/jbsounds/drop_blade.ogg')
	attack_type = "BLADE"
	force = 0.0

/obj/item/weapon/higonokami/attack_self(mob/user as mob)
	if(state)
		src.state = 0.0
		src.force = 0.0
		user.visible_message("[SBLU][chaticon(user)] flicks [src].[_S]")
		playsound(src.loc, 'sound/jbsounds/switchblade_off.ogg', 50, 0)
	else
		src.state = 1.0
		src.force = 10.0
		attack_verb = list("stabbed", "slashed")
		user.visible_message("[SRED][chaticon(user)] flicks [src]![_S]")
		playsound(src.loc, 'sound/jbsounds/switchblade.ogg', 50, 0)

	src.w_class = ((src.state == 1) ? 3 : 1)
	flick("higonokamiflick", src)
	src.icon_state = "higonokami[state]"

	if(src.blood_DNA)
		src.clean_blood()
		src.add_blood(user)

	user.update_clothing()
	return

/obj/item/weapon/higonokami/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(state)	..()
	else		user.visible_message("[SRED][chaticon(user)] threatens [chaticon(M)] with [src]![_S]")
	return


//Molotov Cocktail------
/obj/item/weapon/molotov
	name = "sake bomb"
	desc = "An incendiary device that doubles as an improvised canteen."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "sake0"
	hitsound = list('sound/effects/Glasshit.ogg')
	dropsound = list('sound/effects/Glasshit.ogg')
	attack_type = "BLUNT"
	force = 4.0
	throwforce = 10.0
	w_class = 3.0
	var/lit = 0.0

/obj/item/weapon/molotov/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(!src.lit && ( (istype(W, /obj/item/weapon/zippo) || istype(W, /obj/item/clothing/mask/cigarette)) && W:lit ) )
		user.visible_message("<I>[chaticon(user)] smoothly lights [src] with [chaticon(W)].</I>")
		src.ignite(user)

/obj/item/weapon/molotov/ignite(mob/user)
	if(!src.lit)
		src.lit = 1
		src.icon_state = "sake1"
		playsound(get_turf(src),'sound/jbsounds/lighter_cigarette.ogg', 100, 1)
		return 1
	return

/obj/item/weapon/molotov/throw_impact(atom/hit_atom)
	var/turf/T2 = src.loc

	for(var/turf/unsimulated/floor/T in view(1,src.loc))
		if(prob(15))	continue
		var/obj/machinery/gasoline/G = new/obj/machinery/gasoline(T)
		G.spread_chance = rand(5,8)
		if(src.lit)	G.burn()

	var/obj/O = new/obj/decal/cleanable(T2)
	O.name = "broken sake bottle"
	O.icon = src.icon
	O.icon_state = "sake-1"
	O.desc = "What a waste. Don't let JB-Kouchou see this."
	O.density = 0
	O.anchored = 1
	O.layer = 2
	shake_animation(O)
	playsound(src.loc, (src.lit ? 'sound/jbsounds/molotov_explosion.ogg' : 'sound/jbsounds/window_break.ogg'), 60)
	del(src)
	return


//Flashbang------
/obj/item/weapon/flashbang
	name = "flashbang"
	desc = "\"Chiizu!!!\""
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "flashbang0"
	item_state = "grenade"
	throwforce = 6.0
	w_class = 3.0

/obj/item/weapon/flashbang/attack_self(mob/user as mob)
	if(src.icon_state == "flashbang0")
		src.icon_state = "flashbang1"

		var/obj/item/O = new/obj/item/weapon/ammo_casing(get_turf(src))
		O.name = "flashbang pin"
		O.icon_state = "pin"
		O.desc = "You wonder if you can fit your ... nevermind."

		user.visible_message("[SRED]<I>[chaticon(user)] pulls [chaticon(src)]'s pin!","[SBLU]You pull [chaticon(src)]'s pin.<BR>\
3 seconds left.[_S]")
		for(var/i=0, i<3, i++)	spawn(i*10)	if(src)	playsound(get_turf(src), 'sound/jbsounds/kumakuro_beep.ogg', 100)
		spawn(30)	if(src)		src.detonate()
	..()

/obj/item/weapon/flashbang/proc/detonate()
	if(src.icon_state == "flashbang1")
		playsound(src.loc, 'sound/jbsounds/flashbang.ogg', 100)
		src.visible_message("<B>[chaticon(src)] detonates!</B>")
		src.name = "spent flashbang"
		src.icon_state = "flashbang2"
		var/turf/T = get_turf(src)
		for(var/mob/M in viewers(T))
			var/D = get_dist(T,M)
			if(M.flash)	flick("flash",M.flash)
			M.eye_blurry += 5*(7-D)


//Agent Orange Grenade------
/obj/item/weapon/gasgrenade
	name = "Agent Orange grenade"
	desc = "At least it's not Sarin."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "grenade0"
	item_state = "grenade"
	throwforce = 6.0
	w_class = 3.0

/obj/item/weapon/gasgrenade/process()
	if(isturf(loc))	playsound(src.loc, 'sound/jbsounds/gasbomb_idle.ogg', 100, 0)

/obj/item/weapon/gasgrenade/attack_self(mob/user as mob)
	if(src.icon_state == "grenade0")
		src.icon_state = "grenade1"

		var/obj/item/O = new/obj/item/weapon/ammo_casing(get_turf(src))
		O.name = "grenade pin"
		O.icon_state = "pin"
		O.desc = "You wonder if you can fit your ... nevermind."

		user.visible_message("[SRED]<I>[chaticon(user)] pulls [chaticon(src)]'s pin!","[SBLU]You pull [chaticon(src)]'s pin.<BR>\
3 seconds left.[_S]")
		for(var/i=0, i<3, i++)	spawn(i*10)	if(src)	playsound(get_turf(src), 'sound/jbsounds/kumakuro_beep.ogg', 100)
		spawn(30)	if(src)		src.detonate()
	..()

/obj/item/weapon/gasgrenade/proc/detonate()
	if(src.icon_state == "grenade1")
		if(ishuman(src.loc))
			var/mob/living/carbon/human/H = src.loc
			H.drop_from_slot(src)
			H << "[SRED]The [chaticon(src,1)] gets too hot for your hand![_S]"
			var/hand = (H.hand) ? "l_hand" : "r_hand"
			if(istype(H.organs[hand],/datum/organ/external))
				var/datum/organ/external/E = H.organs[hand]
				E.take_damage(1, rand(5,15))
			H.UpdateDamageIcon()
			H.updatehealth()

		src.visible_message("<B>[chaticon(src)] detonates!</B>")
		src.name = "spent Agent Orange grenade"
		src.icon_state = "grenade2"
		processing_items.Add(src)

		var/datum/effects/system/harmless_smoke_spread/S = new/datum/effects/system/harmless_smoke_spread()
		S.set_up(10,0,src.loc,null)
		S.start(1)
		spawn(rand(560,700))	processing_items.Remove(src)

/obj/item/weapon/gasgrenade/attack_hand(var/mob/user)
	if (src.icon_state == "grenade2" && ishuman(user))
		var/mob/living/carbon/human/H = user
		H << "[SRED]You burn your hand touching the [chaticon(src,1)]![_S]"
		var/hand = (H.hand) ? "l_hand" : "r_hand"
		if(istype(H.organs[hand],/datum/organ/external))
			var/datum/organ/external/E = H.organs[hand]
			E.take_damage(1, rand(4,9))
		H.UpdateDamageIcon()
		H.updatehealth()
		return
	return ..()


//Agent Orange Gas----------------------
/obj/effects/harmless_smoke/agent_orange
	color = "#FF884C"

/obj/effects/harmless_smoke/agent_orange/HasEntered(AM as mob|obj)
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		if(istype(H.wear_mask, /obj/item/clothing/mask/noh/gas))	return
		if(H.reagents && !H.reagents.has_reagent("pow_down"))
			H << "[SRED]<B><I>You take in the Agent Orange fumes!</I></B>[_S]"
			H.emote("cough")
		else if(H.last_special <= world.time && prob(50))
			H.emote("cough")
			H.last_special = world.time + 60
		if(H.reagents && !H.reagents.has_reagent("pow_down", 10))	H.reagents.add_reagent("pow_down", 1)
		H.eye_blurry = min(H.eye_blurry+rand(1,5) , 50)
		H.confused = min(H.confused+rand(1,5) , 15)
		H.oxyloss = min(H.oxyloss+rand(1,3), 40)
		spawn(10)	if(H && src && get_dist(src, H) <= 1)	src.HasEntered(H)

//Breaching Charge------
/obj/item/weapon/bcharge
	name = "breaching charge"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bcharge"
	item_state = "bcharge"
	desc = "Used for breaking in or breaking out. Just don't stay too close."
	w_class = 5.0
	var/det_time = 9

/obj/item/weapon/bcharge/attack_hand(var/mob/user)
	if (src.anchored)
		user << "[SRED]<B><I>The [chaticon(src,1)] is [src.icon_state == "bcharge1" ? "beeping and " : ""]firmly anchored \
		into place!</I></B>[_S]"
		return
	return ..()


/obj/item/weapon/bcharge/afterattack(obj/target, mob/user , flag)
	if(istype(target,/obj/item/weapon/storage/) || !isturf(target) ) return

	var/type_of_target = target.icon_state

	var/turf/del_wall = null
	var/atom/del_topw = null
	var/obj/del_dvdr = null
	var/obj/X = null

	switch(type_of_target)
		if("wall1", "wall1SCR", "wall1F")
			if(target.dir == EAST || target.dir == SOUTHEAST)
				del_topw = null
				del_wall = target
				del_dvdr = null
				if(del_wall)	X = locate(/obj/landmark/block) in get_step(del_wall,EAST)
				if(!X)			X = locate(/obj/landmark/block) in get_step(del_wall,WEST)
			else
				del_topw = target
				del_wall = get_step(target,SOUTH)
				del_dvdr = locate(/obj/wall_divider) in get_step(del_wall,SOUTH)
				if(del_wall)	X = locate(/obj/landmark/block) in get_step(del_wall,SOUTH)
		if("wall2", "wall2F")
			del_wall = target
			del_dvdr = locate(/obj/wall_divider) in get_step(del_wall,SOUTH)
			del_topw = get_step(del_wall,NORTH)
			if(!del_topw)		del_topw = locate(/obj/wall_transparent) in get_step(del_wall,NORTH)
			if(del_topw)		X = locate(/obj/landmark/block) in get_step(del_topw,NORTH)
			if(!X && del_wall)	X = locate(/obj/landmark/block) in get_step(del_wall,SOUTH)

	if (X)
		user << "[SMAG]This looks too sturdy. The charge would be useless.[_S]"
		return

	if (src.icon_state != "bcharge1")
		user.visible_message("[SRED][chaticon(user)] attaches [chaticon(src)] to [chaticon(target)].[_S]",\
		"[SRED]You attach [chaticon(src)] to [chaticon(target)].<BR><B>It will detonate in 10 seconds.</B>[_S]")
		user.drop_from_slot(src)
		src.loc = get_turf(target)
		src.icon_state = "bcharge1"
		src.anchored = 1.0

		for(var/i=0, i<9, i++)	spawn(i*10)	if(src)	playsound(src.loc, 'sound/jbsounds/kumakuro_beep.ogg', 100)

		spawn(det_time*10)
			src.alpha = 0
			src.invisibility = 100


			if(src && src.icon_state == "bcharge1" && src.det_time != -1)
				playsound(src.loc, 'sound/jbsounds/boom2.ogg', 80, gs=1)

				for(var/turf/T in range(2,src))
					var/dist = get_dist(src.loc,T)
					var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=7)
					spawn(dist)
						T.overlays+=I
						if((T in view(2,src)) && !istype(T, /turf/unsimulated/floor/pool))	new/obj/decal/cleanable/scorched_turf(T)
						spawn(dist+10)	T.overlays-=I

				for(var/obj/window/W in range(2,src))	spawn(get_dist(src.loc,W))	W.takeDamage(500)

				for(var/mob/living/carbon/human/H in range(7,src))
					var/D = get_dist(src, H)
					if(H)
						switch(D)
							if(0)	H.gib()
							if(1,2)
								for(var/A in list("chest","groin","head","l_hand","r_hand","l_foot","r_foot","l_arm","r_arm","l_leg","r_leg"))
									if(istype(H.organs[A],/datum/organ/external) && prob(80))
										var/datum/organ/external/E = H.organs[A]
										E.take_damage(1, rand(5,25)/D)
								H.UpdateDamageIcon()
								H.updatehealth()
							if(3,4,5,6,7)	if(H.flash)	flick("gunflash",H.flash)

					if(H && H.client)	H.client.shake(rand(80,160)/D, rand(100,200)/D)

			if(del_topw)
				if(isturf(del_topw) && del_topw.density)	new/turf/unsimulated/floor/cellar(del_topw)
				else if(isobj(del_topw))					del(del_topw)
			if(del_wall)
				for(var/obj/O in del_wall)	if(O != src)	del(O)
				if(isturf(del_wall) && del_wall.density)	new/turf/unsimulated/floor/cellar(del_wall)
			if(del_dvdr)	del(del_dvdr)
			spawn(500)	del(src)
		return


//Beartrap---------------
/obj/item/weapon/beartrap
	name = "bear trap"
	desc = "This anklet would look very nice on a certain mascot."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "beartrap0"
	var/armed = 0.0
	w_class = 4.0

/obj/item/weapon/beartrap/proc/toggle_armed()
	armed = !armed
	icon_state = "beartrap[armed]"

/obj/item/weapon/beartrap/attack_self(mob/user as mob)
	toggle_armed()

	if(!armed)	user << "[SBLU]You disarm [chaticon(src)].[_S]"
	else		user << "[SRED]You prime [chaticon(src)].[_S]"
	playsound(user.loc, (armed ? 'sound/jbsounds/beartrap_open.ogg' : 'sound/jbsounds/beartrap_close.ogg'), 90)

	if(ishuman(user) && loc == user)
		var/mob/living/carbon/human/H = user
		H.update_clothing()

	..()
	return

/obj/item/weapon/beartrap/can_remove(mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/foot = ""
		var/fail = 0
		if(src == H.l_shoe)	foot = "l_foot"
		if(src == H.r_shoe)	foot = "r_foot"

		H << "[SRED]You begin removing [chaticon(src)] from your [parse_zone(foot)]...[_S]"
		if(do_after(H, 600))
			var/chance = H.get_stat("POW")*6
			if(H.get_stat("POW") <= 10)	chance /= rand(2,3)
			if(!prob(chance))	fail = 1
		else					fail = 1

		if(fail)
			playsound(H.loc, 'sound/jbsounds/beartrap_chomp.ogg', 90)
			H.visible_message("[SRED]<B><I>[chaticon(H)] abruptly lets go of [chaticon(src)], clamping it down on [his(H)] ankle!</I></B>[_S]",\
"[SRED]<B><I>You are suddenly interrupted, you abruptly let go of [chaticon(src)] and it clamps back down on your ankle, ripping it off \
gruesomely!</I></B>[_S]")
			if(!H.stat)	H.emote("scream")
			if(H.flash)	flick("pain", H.flash)
			var/datum/organ/external/C = H.organs[foot]
			if(C)	C.droplimb(foot)
			return 0
		toggle_armed()
		return 1
	..()

/obj/item/weapon/beartrap/HasEntered(AM as mob|obj)
	if (ishuman(AM) && armed)
		var/mob/living/carbon/human/H = AM
		var/damaged_leg = ""

		if(istype(H.l_shoe, /obj/item/weapon/beartrap) && !istype(H.r_shoe, /obj/item/weapon/beartrap))			damaged_leg = "r_leg"
		else if(istype(H.r_shoe, /obj/item/weapon/beartrap) && !istype(H.l_shoe, /obj/item/weapon/beartrap))	damaged_leg = "l_leg"
		else if(istype(H.r_shoe, /obj/item/weapon/beartrap) && (istype(H.l_shoe, /obj/item/weapon/beartrap)))	return
		else													damaged_leg = (!H.hand) ? "r_leg" : "l_leg"

		if(damaged_leg)
			var/datum/organ/external/C = H.organs[damaged_leg]
			if(C)
				C.take_damage(rand(20,60), 0)
				C.bleed(22)
				H.UpdateDamageIcon()
				H.updatehealth()
			else	damaged_leg = ""

			src.loc = H
			src.layer = 20
			if(damaged_leg == "r_leg")
				if(H.r_shoe && !istype(H.r_shoe, src.type))	H.drop_from_slot(H.r_shoe)
				H.r_shoe = src
			else if(damaged_leg == "l_leg")
				if(H.l_shoe && !istype(H.l_shoe, src.type))	H.drop_from_slot(H.l_shoe)
				H.l_shoe = src

			playsound(src.loc, 'sound/jbsounds/beartrap_chomp.ogg', 90)
			src.toggle_armed()
			src.add_blood(H)
			if(!H.stat)	H.emote("scream")

			H.visible_message("[SRED][chaticon(H)] steps on [chaticon(src)]![_S]","[SRED]<B>You step on [chaticon(src)]!</B>[_S]")
			H.stunned += rand(4,7)
			H.update_canmove()
		return
	..()



/*****************/
/* General Items */
/*****************/



//Cyanide Capsule---------------
/obj/item/weapon/rc/pill/cyanide
	name = "cyanide capsule"
	desc = "Taken to avoid or skip interrogations."
	icon_state = "pill4"
	chemicals_to_add = list("cyanide"=30)
	w_class = 1.0



//BGS & DOS Memory Extractor-----
/obj/item/weapon/memory_extractor
	name = "memory extractor"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "me_BGS"
	item_state = "whitegloves"
	desc = "Probe your enemies' intuitions, just don't look too deep."
	w_class = 1.0


/obj/item/weapon/memory_extractor/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M) && ishuman(user) && M.mind && user.mind && codes.len == 2)

		if(user.mind.special_role != "B.G.S. Agent" && user.mind.special_role != "D.O.S. Agent")
			user << "[SMAG]I don't know how to use this![_S]"
			return

		if(M == user)
			user << "[SMAG]I already know everything there is to know about myself.[pick("", " Unfortunately."," Sadly.")][_S]"
			return

		if(M.stat != 2)
			user << "[SMAG][chaticon(M)] must be dead before I can do this.[_S]"
			return

		if( (user.mind.special_role == "B.G.S. Agent" && src.icon_state != "me_BGS") || \
			(user.mind.special_role == "D.O.S. Agent" && src.icon_state != "me_DOS") )
			user << "[SMAG]This isn't my [chaticon(src,1)]![_S]"
			return

		playsound(user.loc, 'sound/jbsounds/vampire_fangs.ogg', 80)
		user.visible_message("[SRED][chaticon(user)] sticks [chaticon(src)] into [chaticon(M)]'s temple.[_S]",\
"[SRED]<I>You begin extracting [chaticon(M)]'s vital memories...</I>[_S]")
		if(!do_mob(user, M, 100))	return

		var/mob/living/carbon/human/T = M
		var/mob/living/carbon/human/H = user

		user << 'sound/jbsounds/memoryextract.ogg'
		if(user.mind.special_role == "B.G.S. Agent")
			if(M.mind.special_role == "D.O.S. Agent")
				user << "[SMAG][chaticon(M)] seemed to be the <B>Deep Ocean Society</B> agent. That's one down. Now I know how to[_S] \
<B>Locate the Warhead</B>[SMAG].[_S]"
				if(!(locate(/mob/proc/heist_dig_up) in user.verbs))	user.verbs += /mob/proc/heist_dig_up

				if(T.culprit_points)
					H.culprit_points += T.culprit_points
					H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
					T.culprit_points = 0

			else if(M.mind.special_role == "C.P.S. Agent")
				user << "[SMAG][chaticon(M)] seemed to be the <B>Cherry Popping Society</B> agent. That's one down. The memory extraction \
tells me the codes for disengaging the lock are <B>[codes[1]]</B> and <B>[codes[2]]</B>.[_S]"
				if(T.culprit_points)
					H.culprit_points += T.culprit_points
					H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
					T.culprit_points = 0

			else	user << "[SMAG][chaticon(M)] wasn't anyone important. How unfortunate.[_S]"

		else if(user.mind.special_role == "D.O.S. Agent")
			if(M.mind.special_role == "C.P.S. Agent")
				user << "[SMAG][chaticon(M)] seemed to be the <B>Cherry Popping Society</B> agent. That's one down. The memory extraction \
tells me the first part of the activation code is <B>[codes[1]]</B>.[_S]"
				if(T.culprit_points)
					H.culprit_points += T.culprit_points
					H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
					T.culprit_points = 0

			else if(M.mind.special_role == "B.G.S. Agent")
				user << "[SMAG][chaticon(M)] seemed to be the <B>Black Goop Society</B> agent. That's one down. The memory extraction tells \
me the second part of the activation code is <B>[codes[2]]</B>.[_S]"
				if(T.culprit_points)
					H.culprit_points += T.culprit_points
					H << "[SBLU]<B>You have extracted[_S] [T.culprit_points] [SBLU]<B>ZC from [chaticon(T)].</B>[_S]"
					T.culprit_points = 0


			else	user << "[SMAG][chaticon(M)] wasn't anyone important. How unfortunate.[_S]"

		return
	..()
	return


//Votary Embryo-----------------------
/obj/item/weapon/rc/food/snacks/embryo
	name = "votary embryo"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "embryo"
	desc = "A strange, wriggling, dormant parasite stolen from an I.T.B.E. research lab."
	w_class = 1.0

	hitsound = list('sound/jbsounds/drop_flesh.ogg')
	dropsound = list('sound/jbsounds/drop_flesh.ogg')

	hashiable = 1.0
	amount = 1
	reagent_size_initial = 20
	chemicals_to_add = list("embryo"=20)

//Listening Kit----------------------
/obj/item/weapon/storage/listeningkit
	name = "listening kit"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "listeningkit_closed"
	item_state = "listeningkit"
	desc = "A box for tapping. Makes nice sounds."
	can_hold = list("/obj/item/weapon/bug","/obj/item/clothing/ears/earpiece")
	can_hold_only = 1
	w_class = 1.0

	show_to()
		..()
		icon_state = "[item_state]_opened"

	close()
		..()
		icon_state = "[item_state]_closed"

	New()
		..()
		var/bleh = pick("Z","T","C","O","P","K","J")
		var/obj/E = new/obj/item/clothing/ears/earpiece(src)
		E.name += " " + "([bleh]-0)"
		for(var/i = 1 to 5)
			var/obj/item/weapon/bug/B = new/obj/item/weapon/bug(src)
			B.name += " " + "([bleh]-[i])"
			B.earpiece = E

//Listening Bug-----
/obj/item/weapon/bug
	name = "listening bug"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "bug0"
	desc = "It doesn't look like an insect, and it certainly doesn't bite or sting or suck."
	item_state = "chalk"
	var/obj/earpiece = null
	w_class = 1.0

/obj/item/weapon/bug/attack_self(mob/user as mob)
	if(src.icon_state == "bug0")
		src.icon_state = "bug1"
		user << "[SRED]You activate [chaticon(src)].[_S]"
		user << 'sound/jbsounds/phone_beep_good.ogg'
	else
		src.icon_state = "bug0"
		user << "[SBLU]You deactivate [chaticon(src)].[_S]"
		user << 'sound/jbsounds/phone_beep_bad.ogg'
	..()
	return

/obj/item/weapon/bug/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M

		if(H.bugged)
			user << "[SRED][chaticon(H)] is already bugged.[_S]"
			return

		if(!do_mob(user, H, 30))	return
		if(!H.bugged)
			if(src.dropsound.len)	playsound(user.loc, pick(src.dropsound), 20)
			user.drop_from_slot(src)
			src.loc = H
			src.icon_state = "bug1"
			H.bugged = src
			user << "[SRED]You place [chaticon(src)] around [chaticon(H)]'s neck.[_S]"
		return
	..()


/obj/item/weapon/bug/proc/msg(mob/M as mob, text)
	if(!text || !earpiece || icon_state != "bug1")	return

	if(ishuman(earpiece.loc))
		var/mob/living/carbon/human/H = earpiece.loc
		if(earpiece == H.ears && H != M)
			var/G = M.gender == MALE ? "male" : "female"
			if(M.disguised_as_kumakuro())	G = "beary"
			else if(M.hiding_identity())		G = "mysterious"

			H << "<B><I>\icon[earpiece ][SRED]From [src]:[_S] A [G] voice [text]</I></B>"
	return

//Listening Earpiece------------
/obj/item/clothing/ears/earpiece
	name = "listening earpiece"
	icon_state = "earpiece"
	item_state = "pen"
	desc = "Just keep your hair down and nobody will be any wiser."
	w_class = 1.0

	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')
	dropsound = list('sound/jbsounds/drop_tiny.ogg')

//Control Collar-------------------
/obj/item/clothing/neck/ctrl_collar
	name = "control collar"
	icon_state = "ctrl_collar"
	desc = "Dance, monkey, dance!"
	removable = 0.0
	var/deadman = 0.0
	w_class = 2.0

	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')
	dropsound = list('sound/jbsounds/drop_tiny.ogg')

/obj/item/clothing/neck/ctrl_collar/attack(mob/M as mob, mob/user as mob, def_zone, params)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M

		if(H.neck)
			user << "[SRED][chaticon(H)] already has something on [his(H)] neck.[_S]"
			return

		user.visible_message("[SRED][chaticon(user)] tries putting [chaticon(src)] around [chaticon(H)]'s neck![_S]")
		if(!do_mob(user, H, 90))	return
		if(!H.neck)
			if(src.dropsound.len)	playsound(user.loc, pick(src.dropsound), 20)
			user.drop_from_slot(src)
			src.loc = H
			src.layer = 20
			H.neck = src
		return
	..()

/obj/item/clothing/neck/ctrl_collar/proc/start_beeping()
	var/seconds = 10
	for(var/i=0, i<=seconds-1, i++)	spawn(i*10)	if(src)	playsound(src.loc, 'sound/jbsounds/kumakuro_beep.ogg', 100)
	spawn(seconds*10)	src.detonate()

/obj/item/clothing/neck/ctrl_collar/proc/detonate()
	if(ishuman(src.loc))
		var/mob/living/carbon/human/H = src.loc
		H.drop_from_slot(src)
		src.visible_message("[SRED]<B>[chaticon(src)] detonates!</B>[_S]")

		if(H.organs["head"])
			var/datum/organ/external/E = H.organs["head"]
			E.take_damage(300, 0, "CUT")
			E.take_damage(300, 0, "CUT")
			H.UpdateDamageIcon()
			H.updatehealth()


		playsound(src.loc, 'sound/jbsounds/boom2.ogg', 60)

		for(var/turf/T in view(1,src))
			var/dist = get_dist(src.loc,T)
			var/image/I = image('icons/obj/JB_objs.dmi',"explosion",layer=7)
			spawn(dist)
				T.overlays+=I
				if((T in view(2,src)) && !istype(T, /turf/unsimulated/floor/pool))	new/obj/decal/cleanable/scorched_turf(T)
				spawn(dist+10)	T.overlays-=I


		for(var/mob/living/carbon/human/Z in range(7,src))
			var/D = get_dist(src, Z)
			if(Z && get_dist(src, Z) < 2)
				for(var/A in list("chest","groin","head","l_hand","r_hand","l_foot","r_foot","l_arm","r_arm","l_leg","r_leg"))
					if(istype(Z.organs[A],/datum/organ/external))
						var/datum/organ/external/E = Z.organs[A]
						E.take_damage(rand(0,2), floor(rand(1,5)/(D+1)))
				Z.UpdateDamageIcon()
				Z.updatehealth()

			if(Z && Z.client && D)	Z.client.shake(rand(80,160)/D, rand(100,200)/D)

		spawn(100)	del(src)

//Control Collar Remote--------
/obj/item/weapon/collar_remote
	name = "control collar remote"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "remote0"
	item_state = "remote"
	desc = "You're in total control. Make good use of it."
	w_class = 1.0
	var/obj/item/clothing/neck/ctrl_collar/linked_to = null
	var/delay = 0.0

	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')

	New()
		..()
		var/bleh = "([pick("Z","T","C","O","P","K","J")]-[rand(0,9)])"
		name += " " + bleh
		var/obj/O = new/obj/item/clothing/neck/ctrl_collar(src.loc)
		src.linked_to = O
		O.name += " " + bleh

/obj/item/weapon/collar_remote/attack_self(mob/user as mob)
	src.icon_state = "remote1"

	var/err_msg = ""
	var/pos_msg = ""
	var/D = 0.0

	if(ishuman(user))
		playsound(user.loc, 'sound/jbsounds/phone_beep_good.ogg', 50)
		var/list/L = list("VITALS", "SEDATE", "MESSAGE", "SHOCK", "EXECUTE", "DEADMAN")
		var/A = input(user, "Choose an option.", uppertext(src.name), null) as null|anything in L

		var/mob/living/carbon/human/H = (src.linked_to && ishuman(src.linked_to.loc)) ? src.linked_to.loc : null
		if(H && H.neck != src.linked_to)	H = null

		switch(A)
			if("VITALS")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else
						user << "[SBLU]----------[uppertext(H.real_name)]'S VITALS----------[_S]"
						var/dat = ""
						if(H.stat == 2)			dat += "[SRED]NO VITAL SIGNS DETECTED[_S]<BR>"
						else if(H.stat == 1)	dat += "[SRED]SUBJECT IN CRITICAL STATE[_S]<BR>"
						if(H.oxyloss)			dat += "[SRED]RESPIRATORY DAMAGE PRESENT[_S]<BR>"
						for(var/t in H.organs)
							if (istype(H.organs[t], /datum/organ/external))
								var/datum/organ/external/E = H.organs[t]
								if(!E.brute_dam && !E.burn_dam)	continue
								dat += "<BR>[SRED][uppertext(parse_zone(E.name))] DAMAGE PRESENT[_S]"
						if(!dat)	user << "SUBJECT COMPLETELY HEALTHY"
						else		user << dat
						user << "[SBLU]----------[uppertext(H.real_name)]'S VITALS----------[_S]"

				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."


			if("SEDATE")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H && H.reagents)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else if(H.sleeping || H.stat || H.paralysis)	err_msg = "SUBJECT ALREADY IN A STATE OF UNCONSCIOUSNESS."
					else
						H.reagents.add_reagent("knockout_potion", 20)
						pos_msg = "SUBJECT INJECTED WITH 200mL OF CHLORAL HYDRATE."
						D = 100
				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."


			if("MESSAGE")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H && H.reagents)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else
						var/message = trim(input("What will you tell [H]?", "[H]'s mind", null) as text)
						if(message)
							H << "<B>You hear a voice in your head... <I>[message]</I></B>"
							pos_msg = "BEAMED MESSAGE TO SUBJECT SUCCESFULLY."
							D = 100
						else		err_msg = "MESSAGE CANCELLED."
				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."


			if("SHOCK")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else
						shake_animation(H)
						H.Weaken(rand(0,3))
						playsound(H.loc, 'sound/jbsounds/zap1.ogg', 60, 0)
						if(H.client)	H.client.shake(rand(5,25),rand(15,35))

						var/datum/organ/external/C = H.organs["chest"]
						if(istype(C,/datum/organ/external))
							C.take_damage(0, rand(2,8))
							H.UpdateDamageIcon()
							H.updatehealth()

						pos_msg = "SUBJECT SUCCESFULLY RECEIVED 50v."
						D = 100
				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."


			if("EXECUTE")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else
						if(alert("This will immediately detonate the collar.\nThis will take [H.real_name]'s life.\n\nIs that what you want?",\
"Execute","Yes","Cancel")=="Yes")
							src.linked_to.start_beeping()
						else
							err_msg = "EXECUTION CANCELLED."
				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."


			if("DEADMAN")
				if(!src.linked_to)	err_msg = "NO LINKED COLLAR."
				else if(H)
					if(world.time <= src.delay)						err_msg = "REMOTE NOT YET READY."
					else
						if(!src.linked_to.deadman)
							if(alert("This will activate the Deadman's Switch.\nShould [H.real_name]'s vital signs cease to function,\n the \
collar will immediately explode.\n\nIs that what you want?","Deadman's Switch","Yes","Cancel")=="Yes")
								src.linked_to.deadman = 1
								pos_msg = "DEADMAN'S SWITCH ENABLED."
							else
								err_msg = "DEADMAN'S SWITCH CANCELLED."
						else
							src.linked_to.deadman = 0
							err_msg = "DEADMAN'S SWITCH DISABLED."
				else				err_msg = "NO BIOLOGIC ACTIVITY DETECTED INSIDE COLLAR CIRCUMFERENCE."

	if(!user.stat && !user.blinded && !user.paralysis && !user.stunned && src.loc == user)
		if(err_msg)
			user << "[chaticon(src)] buzzes, \"[SRED][err_msg][_S]\""
			playsound(user.loc, 'sound/jbsounds/phone_beep_bad.ogg', 50)
		else if(pos_msg)
			user << "[chaticon(src)] beeps, \"[SBLU][pos_msg][_S]\""
			playsound(user.loc, 'sound/jbsounds/phone_beep_good.ogg', 50)
			delay = world.time + D


	src.icon_state = "remote0"



//Insta First Aid Kit--
/obj/item/weapon/rc/fak
	name = "Instantaneous First Aid Kit"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "fak1"
	desc = "Hurts so good."
	w_class = 1.0

	reagent_size_initial = 20
	chemicals_to_add = list("heal_all"=20)

/obj/item/weapon/rc/fak/attack_hand(var/mob/user)
	..()
	if (ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit, /obj/item/clothing/suit/teksuit) && !src.reagents.has_reagent("cyanide"))
			H << "[SRED]<B><I>You stealthily make [chaticon(src)] poisonous with your TEK-suit.</I></B>[_S]"
			src.reagents.del_reagent("heal_all")
			src.reagents.add_reagent("cyanide", 20)
	return

/obj/item/weapon/rc/fak/attack(mob/M as mob, mob/user as mob, def_zone, params)
	playsound(user.loc, 'sound/jbsounds/syringe_insert.ogg', 80)

	if(M == user)
		M << "[SBLU]You inject yourself with the [chaticon(src)].[_S]"
		if(reagents.total_volume)
			spawn(5)
				reagents.trans_to(M, reagents.total_volume)
				del(src)
		else	del(src)
		return 1

	else if(ishuman(M) )
		user.visible_message("[SBLU][chaticon(user)] pricks [chaticon(M)]'s skin with the [chaticon(src)].[_S]")
		if(!do_mob(user, M, 50)) return
		user.visible_message("[SBLU][chaticon(user)] injects [chaticon(M)] with the [chaticon(src)]'s chemicals.[_S]")
		if(reagents.total_volume)
			spawn(5)
				reagents.trans_to(M, reagents.total_volume)
				del(src)
		else	del(src)
		return 1

	return 0


//Prototype-IV Beam Katana-----------
/obj/item/weapon/twohanded/beamkatana
	name = "Prototype-IV Beam Katana"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "beam_katana0"
	desc = "Since this is a prototype, the field testing is on you."
	attack_type = "BLADE"
	damtype = "fire"
	hitsound = list('sound/jbsounds/chainsaw_inactive.ogg')
	dropsound = list('sound/jbsounds/drop_axe.ogg')
	w_class = 1.0

	force = 0.0
	force_unwielded   = 0.0
	force_wielded     = 9.0
	change_icon_state = "beam_katana1"


/obj/item/weapon/twohanded/beamkatana/dropped(mob/user)
	if(user && src.wielded)
		src.icon_state = "beam_katana0"
		src.w_class = 1.0
		src.hitsound.Cut()
	..()

/obj/item/weapon/twohanded/beamkatana/attack_hand(var/mob/user)
	..()
	if (ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit, /obj/item/clothing/suit/teksuit) && icon_state == "beam_katana0" && change_icon_state != "beam_katana2")
			H << "[SRED]<B><I>You stealthily disengage the safety mechanisms in [chaticon(src)] with your TEK-suit.</I></B>[_S]"

			src.force_wielded = 18.0
			src.change_icon_state = "beam_katana2"
	return

/obj/item/weapon/twohanded/beamkatana/wield(n as num, mob/user as mob)
	..()
	if(blood_DNA)
		clean_blood()
		add_blood(user)

/obj/item/weapon/twohanded/beamkatana/attack(mob/M as mob, mob/user as mob, def_zone, params)
	..()
	if(src.wielded && M && user == src.loc && prob(15))	src.wield(!src.wielded, user, 1)

//Student Ph. Health Sheet--
/obj/item/weapon/healthsheet
	name = "Blood Type Compability Chart"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "sphs"
	desc = "Exclusively for transfusions, don't even think about prying into your classmates' social lives."
	w_class = 1.0
	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')
	dropsound = list('sound/jbsounds/drop_tiny.ogg')

/obj/item/weapon/healthsheet/attack_self(mob/user as mob)
	if(ishuman(user))
		var/list/L = list()
		for(var/mob/living/carbon/human/H in world)	L |= H.real_name

		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		var/A = input(user, "Choose a student to examine.", src.name, null) as null|anything in L

		if(A)
			if(A in humans)
				var/list/B_types = list("A+","A-","B+","B-","AB+","AB-","O+","O-")
				var/B_type = B_types[(text2ascii(A) % 7)+1]
				var/donors = "A+, A-, B+, B-, AB+, AB-, O+, O-"

				switch(B_type)
					if("AB-")	donors = "O-, B-, A-, AB-"
					if("A+")	donors = "O-, O+, A-, A+"
					if("A-")	donors = "O-, A-"
					if("B+")	donors = "O-, O+, B-, B+"
					if("O+")	donors = "O-, O+"
					if("O-")	donors = "O-"

				user.visible_message("[chaticon(user)] reads the [chaticon(src)].","<B>[SSEX]-----[src.name]----[_S]</B>")
				user << "\icon[humans[A]] <B>[A]</B>: [SRED]<I>[B_type]</I>[_S]"
				user << "\icon[src] <B>Compatible Donors:</B> [SRED]<I>[donors]</I>[_S]"
				var/mob/living/carbon/human/H = findname(A)
				if(H && H.mind && H.mind.relations.len)
					user << "\icon[src] <B>Known Relations:</B>"
					for(var/X in H.mind.relations)	user << "	<B>\icon[humans[X]] [SRED][X][_S]</B>: [SBLU]<I>[H.mind.relations[X]]</I>[_S]"
					if(H && H.mind && H.mind.hate)
						var/Z = H.mind.hate
						if(findname(Z))	user << "	<B>\icon[humans[Z]] [SRED][Z][_S]</B>: [SBLU]<I>Worst Enemy</I>[_S]"
				user << "<B>[SSEX]-----[src.name]----[_S]</B>"
				user << sound('sound/jbsounds/buttonnurse.ogg')

			else	user << "[SRED]<I>The record's been scratched off.</I>[_S]"
	return



//BGS Tongs-----------
/obj/item/weapon/tongs
	name = "tongs"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "tongs0"
	desc = "Gripper of things too hot to handle."
	w_class = 1.0


//Fission Case--------------
/obj/item/weapon/fissioncase
	name = "fission case"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "fissioncase"
	desc = "Holder of things too hot to handle."
	w_class = 2.0
	var/core = 0.0

/obj/item/weapon/fissioncase/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if(istype(W, /obj/item/weapon/tongs) && W.icon_state == "tongs1" && !src.core)
		src.core = 1.0
		W.icon_state = "tongs0"
		user.visible_message("[SGRN][chaticon(user)] puts the <B>fission core</B> inside [chaticon(src)].[_S]",\
"[SGRN]You put the <B>fission core</B> inside [chaticon(src)].[_S]")
		user << "[SBLU](You must now safely store [chaticon(src)] in your person until sunrise.)[_S]"
		playsound(user.loc, 'sound/jbsounds/memoryextract.ogg', 50)
		return
	..()


//CPS Wrench----------
/obj/item/weapon/wrench
	name = "deCom tool"
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "wrench"
	desc = "A specialized hi-tech all-in-one tool for dismantling complex machinery."
	w_class = 3.0
	hitsound = list('sound/jbsounds/drop_crowbar.ogg','sound/jbsounds/crowbar1.ogg')
	dropsound = list('sound/jbsounds/drop_crowbar.ogg')

	attack_type = "BLUNT"
	throwforce = 10
	force = 7.0
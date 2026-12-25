/obj/item/weapon/book
	name = "book"
	icon = 'icons/obj/JB_books.dmi'
	desc = "This could kill a cat if you dropped it."
	dropsound = list('sound/jbsounds/drop_book.ogg')
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg','sound/jbsounds/atk_hard4.ogg')

	throwforce = 6.0

/*
	Stats Book
*/
/obj/item/weapon/book/stats
	name = "On the Attributes of the Modern Student"
	icon_state = "statbook"

/obj/item/weapon/book/stats/attack_self(mob/user as mob)
	var/choice = input(user,"Pick a skill.","Table of Contents",null) as null|anything in list("Power","Intellectual Capacity","Hormonal \
Testosterone","Staying Power","Hand-Eye Coordination")
	if(!choice)	return
	var/description = "WIP"

	switch(choice)
		if("Power")
			description = "<B>POWER</B> is the measurement of one’s capacity to exert force and influence over the world around them. \
It quantifies not just physical strength, but the ability to effectively channel energy to achieve maximum force of impact."
		if("Intellectual Capacity")
			description = "<B>INTELLECTUAL CAPACITY</B> is the mind's ability to smoothly ascertain and unravel intricicacies and reduce \
the strain done on the human brain when performing mentally demanding tasks. <B>INTELLECTUAL CAPACITY</B> is tied to one's logical \
reasoning, critical thinking and general knowledge of complex mechanisms, and is directly correlated to academic performance."
		if("Hormonal Testosterone")
			description = "<B>HORMONAL TESTOSTERONE</B> measures general hormonal equilibrium and vitality of an organism. It is \
generally associated with increased health and physical performance."
		if("Staying Power")
			description = "<B>STAYING POWER</B> is the measure of one's physical resilience and ability to resist against fatigue. \
Swimming and running track are known to improve students' <B>STAYING POWER</B>, as prolonged exercises develop the muscles in order to \
prevent future exhaustion."
		if("Hand-Eye Coordination")
			description = "<B>HAND EYE COORDINATION</B> is the bridge between <B>POWER</B> and <B>INTELLECTUAL CAPACITY</B>, quantifying \
one's mental and physical agilities. This translates directly to the degrees of one's manual dexterity and ability to sharply maneuver \
and react accordingly in fast situations. In ancient teachings, it is said <B>HAND EYE COORDINATION</B> is crucial when handling a blade."

	playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
	var/duration = length(description)
	if(ishuman(user))
		var/mob/living/carbon/human/H = usr
		duration /= H.get_stat("INT")/10
	if(!do_after(user,duration))	return
	playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
	user << "<HR><CENTER>[choice]</CENTER><HR>[SBLU][description][_S]"

/*
	Chemistry Book
*/
/obj/item/weapon/book/chemistry
	name = "Academically Suitable Mixtures"
	icon_state = "chembook"

/obj/item/weapon/book/chemistry/attack_self(mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.get_stat("INT") < 13)
			user << "[SRED]You skim through the pages, trying to make sense out of these complicated words.[_S]"
			return

		var/display_potion = input(user,"Pick a mixture.","Academically Suitable Mixtures",null) as null|anything in list(\
"Power-Up","Cerebrium","Durakine","Synth. T.","Adrenochrome","Green Element")
		if(!display_potion)	return

		var/mixture = chemical_reactions[display_potion]
		var/E1 = element_descriptions[elements_temp_list.Find(copytext(mixture,1,2))]
		var/E2 = element_descriptions[elements_temp_list.Find(copytext(mixture,2,3))]
		var/E3 = element_descriptions[elements_temp_list.Find(copytext(mixture,3,4))]
		var/description = "[E1] + [E2] + [E3]"
		switch(display_potion)
			if("Power-Up")
				description = "This unnamed mixture is resultant from mixing \an [E1] with \an [E2], and then neutralizing said mixture \
with \an [E3]. With dubious side effects, it is known to improve physical force."
			if("Cerebrium")
				description = "This [E3] is reported to increase one's mental faculties and heavily stimulate cerebral circulation. \
It can be synthethized by mixing \an [E1] with a low-grade [E2]."
			if("Durakine")
				description = "Widely used by athletes and performers to increase physical persistance over \
long durations. It appears to be \an [E3], obtained from mixing \an [E1] solution with \an [E2]."
			if("Synth. T.")
				description = "Synthethic Testosterone is a synthetic simulacrum of the androstane steroid, biosynthethized mainly from \
mixing cholesterol with \an [E2] and \an [E3], and it is used as a medication for patients with natural defficiencies. The \
[E1] solution promotes prothein synthesis, and therefore, growth of tissues with androgen receptors, and is vital for hormonal balance."
			if("Adrenochrome")
				description = "Adrenochrome is a violet-colored chemical compound, produced through the mixture of adrenaline and \an \
[E2]. Though studies on this chemical have been sparse and widely unpublished, the scientific consensus agrees that Adrenochrome greatly \
improves one's reaction time and muscular dexterity. It is made by distilling \an [E1] and mixing the leftover substance with \an [E3]."
			if("Green Element")
				description = "The Green Element is a mysterious synthethic [E2] recently discovered by American Scientists. Despite \
concerning aftereffects, including serious temporary dermal discoloration, modern scientists have not yet discerned if Green Element is \
truly harmful. Recent experiments done in New Mexico have concluded that Green Element is a very potent antidepressant. It comes from a \
Chemical Reaction involving \an [E1] and a highly radioactive [E3]."

		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		var/duration = length(description) / (H.get_stat("INT")/10)
		if(!do_after(user,duration))	return
		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		user << "<HR><CENTER>[display_potion]</CENTER><HR>[SBLU][description][_S]"
/*

*/
/obj/item/weapon/book/poisons
	name = "D.O.S. Cookbook"
	icon_state = "poisonbook"
	desc = "The worn pages have nothing even remotely within the law. Better not get caught reading this."

/obj/item/weapon/book/poisons/attack_self(mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.get_stat("INT") < 13)
			user << "[SRED]You skim through the pages, trying to make sense out of these complicated words.[_S]"
			return

		var/display_potion = input(user,"Pick a mixture.","Academically Suitable Mixtures",null) as null|anything in list(\
"T-Toxin","Chloral Hydrate","Hyperlactine","Agent Orange","Anticognitic","Asthenol","Synth. E.","Xylene")
		if(!display_potion)	return

		var/mixture = chemical_reactions[display_potion]
		var/E1 = element_descriptions[elements_temp_list.Find(copytext(mixture,1,2))]
		var/E2 = element_descriptions[elements_temp_list.Find(copytext(mixture,2,3))]
		var/E3 = element_descriptions[elements_temp_list.Find(copytext(mixture,3,4))]
		var/description = ""

		switch(display_potion)
			if("T-Toxin")	description = "TETRODOTOXIN IS A HIGHLY CORROSIVE ACID EXTRACTED FROM KOI FISH AND OTHER MARINE ANIMALS. IT BREAKS \
DOWN ORGANIC AND INORGANIC MATTER ALIKE, RESULTING IN IRREVERSIBLE DAMAGE TO CELLS. IN THE HUMAN BODY, THIS OFTEN LEADS TO ALMOST CERTAIN \
DEATH."

			if("Chloral Hydrate")	description = "CHLORAL HYDRATE IS A POWERFUL HYPNOTIC DERIVED FROM TRICHLOROACETALDEHYDE. DUE TO ITS \
SEDATIVE PROPERTIES, IT IS OFTEN USED IN ANAESTHESIA, BUT HAS ALSO BEEN COMMONLY USED IN TORTURE OR MALICIOUS DRUGGING. IT EASILY \
INCAPACITATES A PERSON AND QUICKLY DEPRIVES THEM OF THEIR WAKING FACULTIES, RENDERING THEM HELPLESS TO THE APPLIER."

			if("Hyperlactine")	description = "HYPERLACTINE IS A HYPERACTIVE PNICTOGEN THAT WHEN INGESTED, ACCUMULATES A SURPLUS AMOUNT OF FAT \
WHICH IS THEN STORED IN THE GLANDULAR TISSUE OF THE UPPER TORSO. THE PROCESS IS SEEMINGLY INHIBITED WHEN THE ORGANISM PRESENTS REGULAR \
TESTOSTERONE LEVELS, OR WHEN INGESTED IN DOSAGES UNDER 100ML/KL (P = 0.08008135)."

			if("Agent Orange")	description = "ORIGINALLY CONCEIVED AS A HERBICIDE, AGENT ORANGE WAS VASTLY USED IN 20TH CENTURY CHEMICAL \
WARFARE AS A HIGHLY TOXIC CARCINOGENIC USEFUL FOR THE LONG-TERM CRIPPLING OF DISSIDENT NATIONS. WHEN INGESTED BY AN ANIMAL, IT PRESENTS \
INSTANTANEOUS THINNING OF BLOOD VESSELS AND MUSCULAR ATROPHY. THE EFFECTS ARE LONG-LASTING AND INVARIABLY RESULT IN A DEATH DELAYED BY \
SEVERAL YEARS."

			if("Anticognitic")	description = "OUR RESEARCH ON CEREBRAL INVOLUTION HAS LED US TO DISCOVER AND SYNTHESIZE MANY POTENT \
ANTICHOLINERGICS THAT WE HAVE NAMED ANTICOGNITICS. THOUGH THEIR SPECIALIZED APPLICATIONS VARY, THEY ALL SHARE THE SAME FUNCTION OF \
BLOCKING NEURAL PATHWAYS WHILE FORTIFYING THE BRAIN'S DEFENSE SYSTEM, RESULTING IN A STATE OF COMPLETE INTELLECTUAL AND PSYCHOLOGICAL \
CONFUSION. WE BELIEVE THAT THIS CHEMICAL GROUP WE HAVE INDEPENDENTLY \"DISCOVERED\" HAS BEEN MALICIOUSLY TRICKLED INTO THE XXXXXXX \
PREFECTURE'S WATER SINCE 195X."

			if("Asthenol")	description = "LIKE CHLORAL HYDRATE, ASTHENOL IS SIMILARLY DERIVED FROM TRICHLOROACETALDEHYDE AND THUS SHARES THE \
SAME TRANQUILIZING PROPERTIES. UPON INGESTING, BLOOD PRESSURE DROPS MASSIVELY AND EXHAUSTION OCCURS MUCH MORE QUICKLY DURING BASIC PHYSICAL \
ACTIVITIES. ASTHENOL IS HIGHLY PREFERRED IN SUBTERFUGE AS ITS SUBTLE EFFECTS ENGINEER PLAUSIBLE DENIABILITY."

			if("Synth. E.")	description = "AN ERSATZ STEROID HORMONE, ITS DISCOVERY IN 193X WAS SILENCED DUE TO ITS SEEMINGLY NONEXISTANT \
MEDICAL APPLIANCES. OTHER USES HAVE BEEN FOUND FOR SYNTHESIZED EXXXXXXX HOWEVER, SUCH AS CAUSING MASSIVE HORMONAL IMBALANCE. ITS PSYCHOSEXUAL \
SIDE EFFECTS SEEM TO BRING ABOUT CATASTROPHIC PSYCHOSOMATIC SYMPTOMS, ESPECIALLY IN MALES."

			if("Xylene")	description = "XYLENE IS A MORE SUBTLE TRANQUILIZER WHICH HEAVILY IMPAIRS MOTOR COORDINATION AND CAUSES A FAINT \
DIZZINESS WHEN INGESTED. OUR TESTS HAVE ALSO SHOWN MASSIVELY DELAYED REACTION TIME, AS WELL AS AN APPARENT SHUTTING OFF OF EMOTIONS."

		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		var/duration = length(description) / (H.get_stat("INT")/10)
		if(!do_after(user,duration))	return
		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		user << "<HR><CENTER>[display_potion]</CENTER><HR>[SRED][description][_S]"
		user << "[SBLU]CHEMICAL MAKEUP:[_S] [E1] [SRED]+[_S] [E2] [SRED]+[_S] [E3]"
/*
	Cookbook
*/
/obj/item/weapon/book/cookbook
	name = "Of Gastronomical Proportions"
	icon_state = "cookbook"

/obj/item/weapon/book/cookbook/attack_self(mob/user as mob)
	var/choice = input(user,"Pick a recipe.","Table of Contents",null) as null|anything in list("The Art of Rice","Oil - Miracle Substance",\
"Temaki","Sushi Maki","Sushi Nigiri","Ramen","Sashimi","Onigiri", "Tempura")
	if(!choice)	return
	var/description = "WIP"

	switch(choice)
		if("The Art of Rice") description = "From the hearts of our mountains to the hearts of all Japanese people, these diminutive grains \
have been an essential part of our culture for as long as the sun has risen.<BR>When handling rice, one must always remember to pay respect \
to the importance of this cereal in our society. Handle the rice with much love and care and this consideration will have a direct positive \
impact in the food's flavour and taste.<BR>Cooking must be done only after thoroughly washing the rice of all its impurities, and the cooking \
pot must have at least 375mL of water for the perfect amount of softness once prepared."
		if("Oil - Miracle Substance") description = "Vegetable oil is a key ingredient in many recipes, and in the kitchen it can truly be \
considered a miracle substance for its ability to permeate anything it touches with luscious palatability. When frying something with oil, \
such as meat or an egg, at least 150mL is required. For deep-frying, at least 300mL."
		if("Temaki") description = " - Cook rice and season with vinegar and salt.<BR> - Set rice diagonally on one side of \
the Nori, leaving a corner empty.<BR> - Add fillings of your choosing, such as negi or raw fish, atop the rice.<BR> - Fold the empty \
corner over the fillings.<BR> - Take the other side of the Nori and begin rolling into a cone shape.<BR> - Seal the edge tightly with \
a grain of rice.<BR> - Serve with tare, shoyu or wasabi."
		if("Sushi Maki") description = " - Cook rice and season with vinegar, sugar and salt.<BR> - Lay a sheet of nori (shiny side down) \
over makisu.<BR> - Spread cooked rice evenly throughout the nori, leaving 1cm at the top.<BR> - Add fillings, such as raw fish, across the \
rice, near its bottom edge.<BR> - Carefully roll makisu over the nori, pressing gently as you go.<BR> - Seal the roll tightly with water.\
<BR> - Use a sharp knife to slice the roll into bite-sized pieces.<BR> - Serve with shoyu, wasabi and gari on the side."
		if("Sushi Nigiri") description = " - Cook rice and season with vinegar and sugar.<BR> - Wet your hands with oil to prevent sticking.\
<BR> - Take a handful of rice and shape it into an oval with your fingers.<BR> - Gently place a slice of fish over the rice.\
<BR> - Serve with shoyu and wasabi on the side."
		if("Ramen") description = "[SRED]The page has been torn off. How will you ever figure out how to cook ramen now?[_S]"
		if("Sashimi") description = " - Chill a slab of fish meat.<BR> - Use a very sharp knife to cut it in thin even slices.<BR> - \
Delicately set the slices on a plate.<BR> - Garnish with shiso leaves or cabbage leaves.<BR> - Serve with shoyu, wasabi or gari."
		if("Onigiri") description = " - Cook rice and let it cool.<BR> - Lightly salt hands to prevent sticking.<BR> - Take a handful of rice \
and shape it into a ball with an empty hand.<BR> - Wrap a sheet of nori around the rice.<BR> - Serve when cooled."
		if("Tempura") description = " - Slice vegetables of your choosing.<BR> - Pour enough vegetable oil into a pot to fully immerse \
		the slices.<BR> - Heat until it boils.<BR> - Carefully place the slices into the boiling oil.<BR> - Remove when lightly golden and \
		remove the excess oil.<BR> - Immediately serve with tentsuyu while hot."

	playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
	var/duration = length(description)
	if(ishuman(user))
		var/mob/living/carbon/human/H = usr
		duration /= H.get_stat("INT")/10
	if(!do_after(user,duration))	return
	playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
	user << "<HR><CENTER>[choice]</CENTER><HR>[SBLU][description][_S]"

//

/obj/item/weapon/book/generic
	icon_state = "generic5"
	item_state = "genericbook"

/obj/item/weapon/book/generic/proc/update(n as text, d as text)
	if(istext(n))	src.name = n
	if(istext(d))	src.desc = d

/obj/item/weapon/book/generic/New()
	..()
	var/R = rand(1,31)
	src.icon_state = "generic[R]"

	switch(R)
		if(1)	update("Art Textbook")
		if(2)	update("English Textbook")
		if(3)	update("History Textbook")
		if(4)	update("Math Textbook")
		if(5)	update("Japanese Textbook")
		if(6)	update("Schoolgirl", "This appears to be a new copy despite its age, only motes of dust upon its surface.")
		if(7)	update("A Collection of Various Haikus", "The poems inside better not be as boring as the title.")
		if(8)	update("In The Ancient Wood", "Hah! Wood! Hah hah!")
		if(9)	update("A Man's Decline", "The cover depicts a figure with a bizzare expression. It reminds you too much of yourself...")
		if(10)	update("The Heian Harem", "This book looks EXPENSIVE! Yellowed pages like golden silk punctuate its value.")
		if(11)	update("Heart Matters", "The pages have that familiar, musty smell of an old volume well-loved.")
		if(12)	update("Virtues of the Samurai", "This hardcover appears very dignified, with beautiful illustrations of Imperial symbols.")
		if(13)	update("The Yokai Bestiary", "You feel like you've seen the thing in the cover before, perhaps in this very school...?")
		if(14)	update("On the Coexistence of Humans & Onis", "It's visibly stained, as if it has weathered many strange encounters.")
		if(15)	update("Gulley's Travels", "Yeeeeeeeouch! The spider illustration looks almost real.")
		if(16)	update("To Serve, Man", "A self-satisfied boy on the cover rubs his stomach, puncturing a comma with his fork.")
		if(17)	update("Painopticon", "The cover is minimalist, clinical, medical, red...")
		if(18)	update("Manga - My Senpai Is A Bunny Girl?!", "The cover is adorned with a busty, pink-haired, red-rabbit-eared girl.")
		if(19)	update("Manga - Tokyo Agent Men", "WOW, these guys look awesome! Why do I just look dorky when I try to wear a suit?!")
		if(20)	update("Manga - Ebony Forevermore", "There's an androgynous dude on the cover. Who told him guys could wear lipstick?")
		if(21)	update("Manga - Magical Sibling High", "Two siblings pout while hugging each other. Do you love or hate each other, damnit?!")
		if(22)	update("Manga - Brave Fighters", "This girl can fly?! Without a plane!? No way! She must be really super, supergirl!")
		if(23)	update("Manga - Bobonga Strikes!", "The cheap pulpy cover shows a very familiar situation: A giant destroying Tokyo... Again.")
		if(24)	update("Manga - Go Go! Race for Mt. Fuji", "Samurais climb up a mountain. You figure this task seems better suited for ninjas.")
		if(25)	update("Manga - Animaru", "You can practically smell the oni's breath.")
		if(26)	update("Manga - Blood on the Carpet", "The cover shows blood... On the carpet.")
		if(27)	update("Manga - Gakura Brawl", "The cover is so damn erotic, I probably know how this is gonna end...")
		if(28)	update("Manga - Sayaba-Kun, Greatest Ninja", "This is a dusty, old manga that my father probably used to read.")
		if(29)	update("Manga - Kuriki-Chan! Honey Magic!", "Another dusty old manga, this one is just a shallow and licentious piece of crap.")
		if(30)	update("Manga - Commando Girls! Slow Life in a Warzone?? Is It Possible?!", "Is DD-32 the model of her gun or her bra size?!")
		if(31)	update("Manga - Last Motocross", "A story of a strange pursuit involving a race of doom, explosions, and motorcycles.")

	if(R >= 18)
		w_class = 2.0
		throwforce = 2.0

/obj/item/weapon/book/generic/attack_self(mob/user as mob)
	var/D

	switch(src.name)
		if("Art Textbook") D = "Covers the fundamental techniques and principles used by famous artists throughout history. \
It covers a wide range of essential artistic practices, from sketching and painting to sculpture and composition."

		if("English Textbook") D = "Covers essential skills for communicating effectively in English, particularly grammar, \
vocabulary, reading, writing, and conversational practices. Who cares about what Americans have to think of Japan, though?"

		if("History Textbook") D = "Provides an in-depth examination of the pivotal events, influential figures, and cultural \
developments that have shaped the course of human civilization. Maybe you'll be in there someday."

		if("Math Textbook") D = "A thorough exploration of fundamental mathematical principles and problem-solving techniques. \
Your parents would be proud you were even taking the time to look at it."

		if("Japanese Textbook") D = "A deep dive into the various scripts, grammar structures, and literary examples of the \
language of the Rising Sun. And if you still can't figure out which way is Rising, you'll be a pro at saying \"I'm lost\" in no time."

		if("Schoolgirl") D = "In 193X, a sensitive and introspective young woman named Sachiko finds herself adrift in the rigid \
social landscape of 193X Japan. After a series of unfortunate events and being alienated from her peers, Sachiko gets into a car accident \
and enters a world entirely unlike her own."

		if("A Collection of Various Haikus") D = "A collection of traditional Japanese haiku poems. Each haiku consists of just \
three lines, yet they are designed to capture brief moments drawn from the natural world and human experience."

		if("In The Ancient Wood") D = "A nostalgic coming-of-age novel set in 196X Tokyo, that follows college student Toru \
Watanabe as he navigates love, loss, and memory, particularly his complex relationship with Naoko, the girlfriend of his deceased best \
friend, and his connection with the eccentric Midori."

		if("A Man's Decline") D = "Tells the story of a man who, due to his alienation from society and inability to understand \
others, masks his true self with a clownish facade, quickly crashing face-first into addiction, failed relationships, and existential despair."

		if("The Heian Harem") D = "A classic work of Japanese literature said to be written by the noblewoman, poet, and \
lady-in-waiting Sakimura Bushiki around the peak of the Heian period, in the early 11th century. It is often considered to be the first \
novel written by a woman to have won global recognition."

		if("Heart Matters") D = "A classic work of Japanese literature about a young man's friendship with his reclusive \
Grandfather and the tragic secret of the elder's past, set during Japan's turbulent shift from feudalism to modernity, exploring themes of \
loneliness, guilt, betrayal, love, and the conflict between tradition and individualism."

		if("Virtues of the Samurai") D = "A classic work of Japanese literature written by the son of a Samurai; the first written \
account of the Samurai code. This work was written to provide practical and moral instruction for all Japanese warriors. It can be accredited \
to setting up the moral framework for Japanese imperialism."

		if("The Yokai Bestiary") D = "From mischievous household spirits to nightmarish abominations, these unsettling entries will \
leave you sleeping with one eye open."

		if("On the Coexistence of Humans & Onis") D = "Supposedly a historical non-fiction book about the synchronicity of how \
human beings evolved alongside Onis. This work, for example, accredits the invention of fire to one slamming into a bundle of logs. \
Controversial, to say the least."

		if("Gulley's Travels") D = "A chronicle of the misadventures of Takeshi-sensei, a repulsive schoolteacher driven to a life \
of exploration after enduring endless ridicule from his students. Takeshi's travels lead him to a horrifying encounter with the Eye-Melting \
Tarantula, a colossal arachnid whose mere presence causes reality to distort and decay."

		if("To Serve, Man") D = "This fork-in-tongue grammar guide reveals how the humble comma can mean the difference between \
serving and being served."

		if("Painopticon") D = "Prescribes a fascinating, permanent cure for the psychological injuries which the brain's natural \
painkillers, endorphines, may temporarily heal in childhood and adolescence, but which often fester into severe psychological diseases in \
adulthood."

		if("Manga - My Senpai Is A Bunny Girl?!") D = "Taro never expected his aloof senpai to have a secret life as a fluffy, \
ear-twitching bunny girl. But as he gets drawn deeper into her enchanting world, Taro must navigate the hijinks and burgeoning feelings \
that come with dating his mesmerizing upperclassman."

		if("Manga - Tokyo Agent Men") D = "Under the city, every night a group of men get together around a pool table and \
determine who they're going to kill through a silent game of pool where no words must be spoken. They let the game speak for them, and that is \
how they decide who must go and who must stay."

		if("Manga - Ebony Forevermore") D = "In a world painted in fourty-one shades of monochrome, a tormented high school outcast \
finds solace in the company of a mysterious, black-clad transfer student from Hell City who shares their pain."

		if("Manga - Magical Sibling High") D = "When a pair of bickering siblings accidentally unlock their latent magical powers, \
they're thrust into the halls of Magical Sibling High. Forced to room together and master their newfound abilities, the reluctant duo must \
put aside their differences to survive this fantastical institution."

		if("Manga - Brave Fighters") D = "Giant squids and world-ending threats are nothing to these Everyday Heroes! A motley crew \
of super-powered vigilantes form the ultimate \"Brave Fighters\" team and always save the day from the wiles of an evil alien overlord named \
Reyong. Because at the end of the day, they are what they are, and what they are is a family!"

		if("Manga - Bobonga Strikes!") D = "During World War II, a kamikaze pilot is shot down and is left to die on the sea after \
being ejected from his plane. Miraculously, he survives and is stranded on a deserted pacific island. When exploring, he accidentally awakens \
Bobonga, a huge automaton who was set to protect the island, though he was hibernating for 3.000 years! Furious with this soldier, he heads \
towards Tokyo taking giant steps across the ocean to ravage the city."

		if("Manga - Go Go! Race for Mt. Fuji") D = "In the early Edo period, a group of young samurai travel across the land \
heading towards Tokyo. One night a comet tears through the sky and hits the peak of Mount Fuji, shaking the Earth and making the Samurai \
amazed. They immediately change their plans, deciding to climb up the mountain so they can be the first ones to investigate the fallen \
celestial object. However, along the way, they start infighting and slowly splitting apart due to their greed and hubris."

		if("Manga - Animaru") D = "Locals have been warned to stay away from the town's seedy cabaret after a dancer goes missing, \
and Oni sightings start being discussed amongst the people. However, the town pervert believes this Oni to be the spirit of Animaru, famous \
deceased busty prostitute, and he brings an equally perverted medium to try and intercept the Oni."

		if("Manga - Blood on the Carpet") D = "A rich top-hat-wearing tycoon is found dead and bloodied by his butler on the \
manor's foyer. Finding himself alone, he immediately runs outside and catches the public's attention, getting a crowd and some policemen \
into the house. But when they've stepped into the foyer, his body's gone but the blood is still on the carpet. They hear the doors and \
windows slamming shut as the manor goes dark."

		if("Manga - Gakura Brawl") D = "An all girl's school is being terrorized by a newly formed group of Yanki girls, wearing \
long skirts and terrorizing the girls who sadly find themselves in the lower echelons of the school's pecking order. So the girls of \
Classroom 3-G form their own vigilante gang, called Gakura, to save the school from this terror!"

		if("Manga - Sayaba-Kun, Greatest Ninja") D = "The protagonist Sayaba-kun just can't catch a break. Every target he's set \
to kill just so happens to be a woman, and he always tries seducing them. But, due to his nonexistant charms and his lacking wits, his \
plans always blow up in his face!"

		if("Manga - Kuriki-Chan! Honey Magic!") D = "Kuriki-Chan wants to be the world's best Karate fighter! But... Shes a girl!! \
No one believes in her until she beats up a huge Sumo, and kickstarts her career as a sexy fighter! The pages stick like they're damned \
siblings, and make strange crunching noises when you try splitting them..."

		if("Manga - Commando Girls! Slow Life in a Warzone?? Is It Possible?!") D = "The year is 209X. Japan has started cloning \
humans to try and solve the birthrate problem! However, they seem to only be able to clone women, and a war strikes out between Japan and \
Neo-Siberia over resources. The Japanese army, of course, is entirely made up of barely-armed, guerilla fighting, Commando Girls!!. \
Could this be the worst war of all time?? Will there be any casualties at all??"

		if("Manga - Last Motocross") D = "Blood Kiro rides his dirtbike across a mountain path one night with his girlfriend, \
when he stops at a barricade set up by his rival, who ambushes him in a fight that results in Kiro's bike being stolen. When working hard as a \
mechanic to replace the stolen bike, he sees his rival win a Motocross contest with it. Enraged, he strives to become \
the best Motocross Biker to beat his rival once and for all."


	if(istext(D))
		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		var/duration = length(D)
		if(ishuman(user))
			var/mob/living/carbon/human/H = usr
			duration /= H.get_stat("INT")/10
		if(!do_after(user,duration))	return
		playsound(user.loc, 'sound/jbsounds/paper_flip.ogg', 35)
		user << "<HR><CENTER>[name]</CENTER><HR>[SBLU][D][_S]"
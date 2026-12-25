/mob/living/carbon/human/proc/spawntext()
	var/list/error_handling = list("classroom","detention","da_pool","janitors_closet","computer_lab","vend","bench","chess","home_ec","lab")

	switch(spawntext)

//Classroom
		if("classroom")
			var/n = 0.0
			for(var/mob/M in view(7,src.loc))	n++
			switch(n)
				if(1)
					var/X = rand(1,5)
					switch(X)
						if(1)	spawntext = "The bell woke me up! Just how long was I asleep?!"
						if(2)	spawntext = "Studying here alone. I like it more than my home, that's for sure..."
						if(3)	spawntext = "Just got done studying [pick("physics","algebra","trigonometry","history","geography",\
"English")]. I better find someone to walk home with now that the bell rung."
						if(4)	spawntext = "I must've fallen asleep during class, but I guess [pick(first_names_male)]-Sensei didn't notice."
						if(5)	spawntext = "URGH! My desk's full of drool."



				if(2)
					var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(7, src)
					var/subject = pick("physics","algebra","trigonometry","history","geography","English")
					spawntext = "[other] and I have been studying for next week's [subject] test. We had agreed to walk home together, \
and now it seems like it's time to do so."
					other.spawntext = "[src] and I have been studying for next week's [subject] test. We had agreed to walk home together, \
and now it seems like it's time to do so."



				if(3 to 10)
					var/club = pick("Chess","Art","Science","Manga","Anime","Debate")
					var/text = pick("We just wrapped up the first [club] Club meeting, now we're putting the desks back in place.",\
"I've been cleaning the classroom with the others. Finally, the bell rung!","Wrapping up today's [club] Club meeting. I better find someone \
to walk home with now that the bell rung.")
					for(var/mob/living/carbon/human/H in view(7,src.loc))	H.spawntext = text





//In front of Principal's Office
		if("detention")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(2, src)
			var/teacher = pick(first_names_male)

			if(other)
				var/X = rand(1,3)
				switch(X)
					if(1)
						spawntext = "[teacher]-Sensei sent [other] and I to the principal's office for fighting in the hallway. It's not my \
fault, that [other.gender == MALE ? "idiot" : "bitch"] started it!"
						other.spawntext = "[teacher]-Sensei sent [src] and I to the principal's office for fighting in the hallway. It's all \
[his(src)] fault, not mine!"
					if(2)
						spawntext = "[teacher]-Sensei sent me here on some power trip. I don't even want to think about \
it. I wonder what [other] is in here for, though?"
						other.spawntext = "I've been waiting on JB-Kouchou for quite a while now. What's taking him so long?"
					if(3)
						spawntext = "I just came down here to pick up some paperwork. What's [other] doing here?"
						other.spawntext = "[teacher]-Sensei sent me here for [pick("getting into a fight","stealing","vandalizing",\
"tardiness","violating the dress code","sleeping in class")]. I don't even want to talk to anyone about it."
			else
				var/X = rand(1,4)
				switch(X)
					if(1)	spawntext = "I was waiting for my parents to pick me up, but they never came... [pick("Dad must be out drinking \
again.","Mom's busy again, I suppose.","Dad's busy again, I suppose.","Mom must've gone out with her friends again.","Strangely, the \
faculty telephone never rung, and now the school is almost vacant.","Guess I'll find someone to walk me home.")]"
					if(2)	spawntext = "I just got out of detention for [pick("getting into a fight","stealing","vandalizing","tardiness",\
"violating the dress code","pranking the Prez","sleeping in class")]. The bell rang, so I[pick(" should just leave.","'ll stay here so I \
dont get in more trouble.")]"
					if(3)	spawntext = "I've been waiting to pick up some paperwork regarding my transfer to a new school. I've been waiting \
way too long, though... Is JB-Kouchou even here?"
					if(4)	spawntext = "[teacher]-Sensei sent me to the principal's office for \
[pick("getting into a fight","stealing","vandalizing","tardiness","violating the dress code","sleeping in class")], but I don't think \
JB-Kouchou is even here. What a waste of time."





//Classroom as D.A. - Pool Episode
		if("da_pool")
			var/X = rand(1,7)
			switch(X)
				if(1)	spawntext = "Sunlight... It's blindingly bright today. My throat burns for their blood, and yet I must stay here..!"
				if(2)	spawntext = "Everyone is down at the pool, laughing... I'll pretend I was sick should they come asking."
				if(3)	spawntext = "The smell of their wet skin is driving me insane. This was deliberate. I know it. They're messing with me!"
				if(4)	spawntext = "They're trying to snuff me out. Did they think I would fall for the sunlight trap that easily?"
				if(5)	spawntext = "...A stomachache..? The plebs should buy it, but I don't think my hunters will. I better be cautious."
				if(6)	spawntext = "I \"fell asleep\", isn't that right? If my pursuers don't believe it, well... Tonight will have to be \
the night."
				if(7)	spawntext = "\"Preparing the classroom for my club's next meeting\", what a perfect alibi! Such a role model, aren't \
I?!"





//Utility Closet
		if("janitors_closet")
			var/X = rand(1,5)
			switch(X)
				if(1)	spawntext = "I just got done cleaning[pick(" my homeroom", " the roof", " the laboratory", "")], and I came back here \
to return [pick("the broom", "the mop", "a rag")]. [pick("This place is giving me the creeps, though, I better go soon...", \
"I got lost in thought however, and was brought back by the bell.", \
"I decided to stay here though, since it's so quiet.", \
"I was relieved the Janitor wasn't here today.")]"
				if(2)	spawntext = "I snuck in here to [pick("take a quick nap","hide from the student council","skip physical education",\
"cut class","avoid walking home with my idiotic classmates")]. I wonder what time it is now?"
				if(3)	spawntext = "I was looking for [pick("a spare key to the girl's room","a mop","a broom","a hidden stash of manga")] in \
these boxes. [pick("This place gives me the creeps","I don't feel safe here","This place brings back bad memories","I've watched enough \
anime to be wary of places like this though","I'm not very fond of the Janitor though","A faculty member might catch me here though")], \
so I better grab what I need and get out quick."
				if(4)	spawntext = "[pick("Well, I just like being here... That's not so weird, is it? Everyone should have a happy place!",\
"I came up here to grab some soap, since there was none left in the bathroom.","Finishing my protection of the school's Souji time by \
cleaning up around the place! None of the slobs here care about cleanliness anymore! It's shameful.","I was thinking of setting up a prank \
with one of these buckets and one of the doorways.")]"
				if(5)	spawntext = "[pick(first_names_male)]-Sensei asked me to clean the halls as punishment for falling asleep in class. \
[pick("I didn't finish, but it looks like I've been saved by the bell.","Looks like I finished right before school ended.")]"

			if(src.mind)
				if(src.mind.special_role == "Culprit" || src.mind.special_role == "ITBE Operative" || src.mind.accomplice_to)
					spawntext = "Cleaning up, of course. And I have to make it quick, too."
				else if(src.mind.special_role == "Sleeper")
					spawntext = "I hid away from the others for a while, but nothing's changed. I feel filthy and despicable."



//Computer - language Lab
		if("computer_lab")
			var/X = rand(1,4)
			switch(X)
				if(1)	spawntext = "I was reading up on [pick("the Edo Period", "the French Revolution", "the FUTA tax", "Gulley's Travels", \
"the Meiji Restoration", "World War II", "ancient poetry", "some crap")] for a project, but I'm getting tired..."
				if(2)	spawntext = "I was playing [pick("Brave Fighters Online","Monster Hunger","Miitadakii High","on an XNES emulator",\
"my favorite eroge","my favorite bullet-hell game","my favorite netoge")] for hours, but I better quit now that the bell rung!"
				if(3)	spawntext = "I was trying to bypass the school firewall to access [pick("a blocked website","the administrative \
database","a sketchy forum","my favorite netoge")], but the served booted me out. I better leave before a faculty member comes over."
				if(4)	spawntext = "I was browing a [pick("blog","forum","NicoNico channel","strange website")], and ended up finding \
[pick("a bunch of pictures of naked women","some incriminating pictures of a certain classmate","some incriminating photos of a certain \
faculty member","some crap that freaked me out!!")]!"

			if(src.mind)
				if(src.mind.special_role == "Culprit" || src.mind.special_role == "Dead Apostle")
					spawntext = "I just finished writing up something wicked, but I don't know if I should post it..."
				else if(src.mind.special_role == "Parasite Hunter")
					spawntext = "I've absorbed all the information I needed to. My mission has never been clearer. I now know what I must do."
				else if(src.mind.special_role == "ITBE Operative")
					spawntext = "Killing time. I'm tired of killing to ensure everything goes right."
				else if(src.mind.special_role == "Sleeper")
					spawntext = "I just saw something I don't think I was meant to see. I feel horrible and uneasy."



//Vending machine - pool, hallway
		if("vend")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(2, src)
			var/soda = "<B>[pick("C.C. Lemon","Calpis","Dk Pepper","Bepsi","Coco Cola")]</B>"

			if(other)
				var/X = rand(1,6)
				switch(X)
					if(1)
						spawntext = "Trying to think of what to buy! Maybe I should ask [other]?"
						other.spawntext = "I stopped by to get a [soda] before going back home. Funny, [src] has been here for ages."

					if(2)
						spawntext = "Right! I was just about to buy [other] a [soda]."
						other.spawntext = "Waiting on that [soda] that [src] promised me. [pick("Alright!","")]"

					if(3)
						spawntext = "[other] helped me out on a project earlier, so I'm buying [him(other)] a [soda]."
						other.spawntext = "Being rewarded with a [soda] for helping [src] out on a project.[pick(" Good old friends are \
great blessings!"," It really pays to be brilliant!"," [capitalize(he(src))]'s too nice!"," I don't even like it, but I'll take it.",\
" My favorite!")]"


					if(4)
						spawntext = "I lost a bet to [other], and [he(other)] wants me to buy [him(other)] a [soda]..."
						other.spawntext = "I won a bet, and now that [src] has to buy me a [soda]!"

					if(5)
						spawntext = "I was just wasting time thinking about nothing, but I'm kind of in an awkward position now that \
[other] came over."
						other.spawntext = "I stopped by to get a [soda] before going back home. Funny, [src] has been here for ages."

					if(6)
						spawntext = "I want a [soda], but I don't want to waste MY money... I know! I'll bug [other]."
						other.spawntext = "I stopped by to get a [soda] before going back home. Funny, [src] has been here for ages."
			else
				var/X = rand(1,5)
				switch(X)
					if(1)	spawntext = "Thinking of giving someone a gift. So much to choose from, so many friends to give to..."
					if(2)	spawntext = "Buying a [soda] when my Yen got stuck in the slot. [pick("Maybe a swift kick will dislodge \
it?","Guess I'll settle for whatever falls out.","Guess I should give up on that [soda]...","Everything's going wrong today...")]"
					if(3)	spawntext = "I stopped by to get a [soda] before going back home."
					if(4)	spawntext = "Just wasting time thinking about nothing. The vending machines are great for looking busy."
					if(5)	spawntext = "Checking out the options before going back home. It's become a habit at this point."





//Bench - courtyard, rooftop
		if("bench")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(1, src)

			if(other)
				var/X = rand(1,2)
				switch(X)
					if(1)
						var/activity = pick("go over homework together","share some snacks","talk about who we like","talk about manga",\
"talk about games","talk about music","hang out","make fun of our classmates","walk home together")
						spawntext = "I asked [other] to meet me here so we could [activity].[pick(""," It's surprisingly peaceful.")]"
						other.spawntext = "[src] invited me here so we could [activity].[pick(""," It's surprisingly peaceful here.",\
"There's always been something off about [him(src)], but I just can't place my finger on it...","")]"
					if(2)
						spawntext = "I was sitting alone [pick("studying","enjoying the quiet breeze","thinking about upcoming exams",\
"revising my essay","writing a love letter","thinking about life","thinking about my friends")], and [other] decided to sit down with me.\
[pick(" I want to be alone...","I wonder what [he(other)] wants to talk about?","","","")]"
						other.spawntext = "I saw [src] sitting here alone, so I decided to say hi. I should strike a conversation!"
			else
				spawntext = "I was sitting here [pick("studying","enjoying the quiet breeze","thinking about upcoming exams",\
"revising my essay","writing a love letter","thinking about life","thinking about my friends")], but I should probably get moving now that \
the bell rung."




//Chessboard
		if("chess")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(2, src)

			if(other)
				var/X = rand(1,4)
				var/game = pick("chess","checkers","shogi")
				switch(X)
					if(1)
						var/excuse = pick(" still haven't decided who goes first"," don't really know how to play","'re getting bored")
						spawntext = "I challenged [other] to a game of [game], but we[excuse]..."
						other.spawntext = "[src] challenged me to a game of [game], but we[excuse]..."
					if(2)
						spawntext = "I just beat [other] in a game of [game]! [pick("What a loser!","I'm the best!","I feel bad, though...",\
"I'm gonna rub it in [his(other)] face!","We shook hands.","I don't think [he(other)]'s very happy about it.")]"
						other.spawntext = "[src] just beat me in a game of [game]. [pick("I hate that [src.gender == MALE ? "idiot" : \
"bitch"].","Now [he(src)]'s showboating...","I never liked that crap anyway.","I must become better than [him(src)]!","I need to train!",\
"I really admire [him(src)]...")]"
					if(3)
						spawntext = "I brought [other] with me to study. We have our textbooks, now we just need to get this crap out of the \
table."
						other.spawntext = "[src] brought me here to study with [him(src)]. [pick("Didn't say what, though...","I think \
that's [his(src)] way of asking for help.","I think I need more help than [he(src)] does...")]"
					if(4)
						spawntext = "I dragged [other] here to show [him(other)] my new [game] strategy. [capitalize(he(other))] looks lost, \
but [pick("I'll go easy for our first match.","I told myself I'd kick [his(other)] newbie ass!","I'm sure [he(other)]'ll catch on.")]"
						other.spawntext = "[src] dragged me here to show me his new [game] strategy. I really don't understand any of it..."

					if(5)
						spawntext = "[other] and I have been practicing for JB High's annual [game] tournament. [pick("Honestly, [he(other)]'s \
kind of hopeless though...","The only problem, [he(other)] sucks at [game].","[capitalize(he(other))]'s a way better player than I am!", \
"We both have a great chance at winning... I just know it.","I've lost every single game, though.", "I've won every single game!",\
"I feel like [he(other)]'s been making more progress than me!","[other] really needs to pick up the slack!")]"
						other.spawntext = "[src] and I have been practicing for JB High's annual [game] tournament. [pick("Honestly, \
[he(src)]'s kind of hopeless though...","The only problem, [he(src)] sucks at [game].","[capitalize(he(src))]'s a way better player than I \
am!", "We both have a great chance at winning... I just know it.","I've lost every single game, though.", "I've won every single game!",\
"I feel like [he(src)]'s been making more progress than me!","[src] really needs to pick up the slack!")]"
			else
				var/X = rand(1,5)
				switch(X)
					if(1)	spawntext = "I was setting up the board to [pick("analyze a classic grandmaster match","analyze a tactical \
opening I read about","play with myself")], but now I'm getting board... Maybe someone will challenge me soon."
					if(2)	spawntext = "I sat down here to study since the library was empty. I like the tranquility."
					if(3)	spawntext = "I'm bored out of my mind trying to find something to do in this crappy library! Maybe the \
computer lab could be fun?"
					if(4)	spawntext = "I was looking for a book called \"[pick("A Man's Decline","Schoolgirl","Painopticon",\
"The Heian Harem","Gulley's Travels","Tokyo Agent Men","Brave Fighters","Ebony Forevermore","My Senpai Is A Bunny Girl?!","Kuriki-Chan",\
"Magical Sibling High","The Redhead Principal Can Not Be This Cute!","Kimiko-Chan","Corruption")]\", but the Librarian wasn't here. Do I \
really want to sift through all these bookshelves?"
					if(5)	spawntext = "I noticed the chessboard's pieces had been scattered all over the floor. I just couldn't leave it \
like that..."




//Home Ec.
		if("home_ec")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(6, src)

			if(other)
				var/X = rand(1,2)
				switch(X)
					if(1)
						spawntext = "I invited [other] to help make bento boxes for next week. [pick("[capitalize(he(other))] already \
messed up the first batch. ","[capitalize(he(other))]'s a surprisingly good cook. ","[capitalize(he(other))]'s a real show-off, though. ")]\
[pick("","This is going to take all evening.")]"
						other.spawntext = "[src] invited me to help make bento boxes for next week. [pick("This could be fun!","I'm a pretty \
bad cook, though.","[capitalize(he(src))]'s a pretty bad cook, though.","I don't think either of us have the faintest clue of what we're \
doing!","I'll let [him(src)] take the lead!","Maybe I should take over!","")]"
					if(2)
						var/food = pick("sashimi","onigiri", "ramen", "tempura", "Nasu Surprise", "a cake", "sushi nigiri","sushi temaki")
						spawntext = "I convinced [other] to help me make [food]. [pick("This is going to take all evening...","I have a bad \
feeling about this, though.","")]"
						other.spawntext = "[src] convinced me to help [him(src)] make [food]. [pick("This could be fun!","I'm a pretty \
bad cook, though.","[capitalize(he(src))]'s a pretty bad cook, though.","I don't think either of us have the faintest clue of what we're \
doing!","I'll let [him(src)] take the lead!","Maybe I should take over!","")]"
			else
				spawntext = "Class already ended, but I stayed behind to [pick("finish learning how to make temaki",\
"study a recipe for a project","wipe down the counters before Sensei notices I'm still here")]."




//Laboratory
		if("lab")
			var/mob/living/carbon/human/other = locate(/mob/living/carbon/human) in oview(1, src)

			if(other)
				spawntext = "I convinced [other] to stay after science class to help me with a science project setup, but \
[he(other)] doesn't seem very enthralled with being here..."
				other.spawntext = "[src] convinced me to stay here after science class for some stupid project, but I really want \
to get out already. Oh! There's the bell!"
			else
				var/X = rand(1,2)
				switch(X)
					if(1)	spawntext = "I was measuring out [pick("chemical reagents","dissection samples","physics pendulum times")] for \
	science class. I hope this flask doesn't [pick("start bubbling weirdly","turn into a weird shade of purple")] while I'm unsupervised."
					if(2)	spawntext = "School already ended, but I stayed behind to clean up the [pick("equipment","dissection trays",\
	"glassware")] from our last lab. Sensei already left, so I better lock up before I get blamed for anything missing."






	if(!(spawntext in error_handling))	src << "[SMAG]<B>Where was I?..</B> <I>[spawntext]</I>[_S]<BR>"
/obj/vending
	name = "Vendomat"
	desc = "A generic vending machine."
	icon = 'icons/obj/JB_objs.dmi'
	icon_state = "vend_snack"
	anchored = 1
	density = 1
	filters = filter(type="drop_shadow", size=1, x=0)
	var/vend_ready = 1
	var/product_paths = ""
	var/product_amounts = ""
	var/product_prices = ""
	var/list/product_records = list()
	var/extended_inventory = 0
	var/coins_amount = 0.0
	var/hacked = 0.0

/obj/vending/coffee
	name = "coffee machine"
	desc = "BOSS - You're not sure if you like it for the name, or because it's the only option."
	icon_state = "vend_coffee"
	product_paths = "/obj/item/weapon/rc/food/drinks/coffee;/obj/item/weapon/rc/food/drinks/coffee/boss;\
/obj/item/weapon/rc/food/drinks/coffee/jyogia;/obj/item/weapon/rc/food/drinks/coffee/pyre"
	product_amounts = "5;5;5;5"
	product_prices = "110;100;120;125"

/obj/vending/snack
	name = "snack machine"
	desc = "You don't know what to take first: the snacks or the Yen."
	product_paths = "\
	/obj/item/weapon/hashi;\
	/obj/item/weapon/storage/oreos;\
	/obj/item/weapon/rc/food/snacks/senbei;\
	/obj/item/weapon/rc/food/snacks/meiji;\
	/obj/item/weapon/rc/food/snacks/kitkat;\
	/obj/item/weapon/storage/cigarettes/pooky;\
	/obj/item/weapon/storage/gum;\
	/obj/item/weapon/rc/food/drinks/cola;\
	/obj/item/weapon/rc/food/drinks/cola/dkpepper;\
	/obj/item/weapon/rc/food/drinks/cola/bepsi;\
	/obj/item/weapon/rc/food/drinks/cola/panta;\
	/obj/item/weapon/rc/food/drinks/cola/melon;\
	/obj/item/weapon/rc/food/drinks/cola/nineup;\
	/obj/item/weapon/rc/food/drinks/cola/cclemon;\
	/obj/item/weapon/rc/food/drinks/cola/calpis;\
	/obj/item/weapon/rc/food/drinks/cola/mitsuya;\
	/obj/item/weapon/rc/food/drinks/cola/ramune;\
	/obj/item/weapon/rc/food/drinks/cola/pukari"
	product_amounts = "5;5;5;10;10;5;10;5;5;5;5;5;5;5;5;5;5;5"
	product_prices = "100;175;170;150;150;150;100;100;100;100;100;100;100;115;120;120;125;125"

/obj/vending/cigarette
	name = "cigarette machine"
	desc = "I'm guessing this is meant for the teachers only."
	icon_state = "vend_cigs"
	product_paths = "/obj/item/weapon/storage/cigarettes/gaster;/obj/item/weapon/storage/cigarettes/mildraven;\
/obj/item/weapon/storage/cigarettes/warlboro;/obj/item/weapon/storage/cigarettes/heaven;/obj/item/weapon/storage/cigarettes/lucky;\
/obj/item/weapon/storage/cigarettes/cope;/obj/item/weapon/zippo"
	product_amounts = "5;5;5;5;5;5;3"
	product_prices =  "400;400;400;400;400;400;800"

/datum/data/vending_product
	var/product_name = "generic"
	var/product_path = null
	var/amount = 0
	var/price  = 0
	var/display_color = "blue"

/obj/vending/New()
	..()
	spawn(4)
		var/list/temp_paths = dd_text2List(src.product_paths, ";")
		var/list/temp_amounts = dd_text2List(src.product_amounts, ";")
		var/list/temp_prices = dd_text2List(src.product_prices, ";")
		if ((isnull(temp_paths)) || (isnull(temp_amounts)) || (temp_paths.len != temp_amounts.len))	return

		src.build_inventory(temp_paths,temp_amounts,temp_prices)
		return

	return

/obj/vending/proc/build_inventory(var/list/path_list,var/list/amt_list,var/list/price_list)

	for(var/p=1, p <= path_list.len ,p++)
		var/checkpath = text2path(path_list[p])
		if (!checkpath)
			continue
		var/obj/temp = new checkpath(src)
		var/datum/data/vending_product/R = new /datum/data/vending_product(  )
		R.product_name = capitalize(temp.name)
		R.product_path = path_list[p]
		R.price = text2num(price_list[p])
		R.display_color = pick("red","blue","green")

		R.amount = text2num(amt_list[p])
		src.product_records += R

		del(temp)

//			world << "Added: [R.product_name]] - [R.amount] - [R.product_path]"
		continue
	return

/obj/vending/proc/updateUsrDialog()
	for(var/mob/M in viewers(1, src))	if ((M.client && M.machine == src))	src.attack_hand(M)

/obj/vending/attackby(obj/item/weapon/W as obj, mob/user as mob)
	if (istype(W, /obj/item/weapon/sheet/yen))
		var/obj/item/weapon/sheet/yen/Y = W
		coins_amount += Y.amount
		playsound(src.loc, 'sound/jbsounds/key2.ogg', 25, 0)
		user << "The machine now holds ¥[coins_amount]."
		user.drop_item()
		src.updateUsrDialog()
		del(W)
		return
	else if (isgrab(W))
		var/obj/item/weapon/grab/G = W
		if(G.attempt_face_slam())	return face_slam(G)
	else
		..()

/obj/vending/attack_hand(mob/user as mob)
	user.machine = src

	if(ishuman(user) && !src.hacked)
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit,/obj/item/clothing/suit/teksuit))
			src.hacked = 1.0
			if(src.product_records.len)	for(var/datum/data/vending_product/R in src.product_records)	R.price = 0.0
			H << "[SRED]<B><I>You disengage the monetary mechanisms on [chaticon(src)] with your TEK-suit.</I></B>[_S]"

	var/dat = "<HTML><HEAD><STYLE>.right{float:right;}.left{float:left;}</STYLE></HEAD><BODY><TT><b>Select an item:</b><br>"

	if (src.product_records.len == 0)
		dat += "<font color = 'red'>No product loaded!</font>"
	else
		for (var/datum/data/vending_product/R in src.product_records)
			dat += "<FONT color = '[R.display_color]' class=\"left\"><B>(<S>Y</S>[R.price]) [R.product_name]</B>: [R.amount]</font>"
			dat += "<span class=\"right\">[R.amount > 0 ? "<a href='byond://?src=\ref[src];vend=\ref[R]'>Vend</A>" : \
			"<font color = 'red'>SOLD OUT</font>"]</span><br>"

		dat += "<HR><U><B><FONT COLOR = 'YELLOW'>Coins:</FONT></B></U><A HREF='byond://?src=\ref[src];coins=1'>[coins_amount]</A>"
		dat += "</TT></BODY></HTML>"

	user << browse(dat, "window=vending")
	onclose(user, "vending")
	return

/obj/vending/Topic(href, href_list)
	if(usr.stat || usr.restrained())	return

	if ((usr.contents.Find(src) || (in_range(src, usr) && istype(src.loc, /turf))))
		usr.machine = src
		usr.friendly_approach(src)
		if ((href_list["vend"]) && (src.vend_ready))
			src.vend_ready = 0 //One thing at a time!!
			var/datum/data/vending_product/R = locate(href_list["vend"])
			if (!R || !istype(R))
				src.vend_ready = 1
				return
			var/product_path = text2path(R.product_path)
			if (!product_path)
				src.vend_ready = 1
				return

			if (R.price > coins_amount)
				playsound(src.loc, 'sound/jbsounds/vend_button.ogg', 60)
				src.visible_message("[SRED]\icon[src] Insufficient balance.[_S]")
				src.vend_ready = 1
				return

			if (R.amount <= 0)
				src.vend_ready = 1
				return

			R.amount--
			coins_amount -= R.price

			playsound(src.loc, 'sound/jbsounds/vend_eject.ogg', 80)
			spawn(rand(5,8))
				var/obj/item/O = new product_path(get_turf(src))
				shake_animation(O)
				src.vend_ready = 1
				return

			src.updateUsrDialog()
			return

		else if (href_list["coins"])
			if(!ishuman(usr)) return
			var/mob/living/carbon/human/H = usr
			if (H.hands.dir == SOUTH && H.l_hand)
				usr << "[SRED]You try to shove [H.l_hand] in the coin slot to no avail![_S]"
				return
			if (H.hands.dir == NORTH && H.r_hand)
				usr << "[SRED]You try to shove [H.r_hand] in the coin slot to no avail![_S]"
				return
			var/new_amount = input("How much to take?","Yen") as num
			new_amount = floor(new_amount) // no cents
			if(new_amount > coins_amount) new_amount = coins_amount
			if(new_amount <= 0 || coins_amount - new_amount > coins_amount)	return
			if(!(usr.contents.Find(src) || (in_range(src, usr) && isturf(src.loc))))	return
			var/obj/item/weapon/sheet/yen/F = new /obj/item/weapon/sheet/yen(src.loc)
			F.amount	  = new_amount
			coins_amount -= new_amount
			F.attack_hand(usr)
			playsound(usr.loc, 'sound/jbsounds/vend_coins.ogg', 80)
			usr << "[SGRN]You take ¥[F.amount].[_S]"
			src.updateUsrDialog()
			return
		src.updateUsrDialog()
	else
		usr << browse(null, "window=vending")
		return
	return
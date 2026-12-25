/mob/living/carbon/human
	name = "human"
	real_name = "unknown"
	icon = 'icons/mob/mob.dmi'
	icon_state = "m-none"
	filters = filter(type="drop_shadow", size=1, x=0)

	var/h_color = "#000000"
	var/e_color = "#000000"
	var/h_style = "bald"
	var/s_tone = 0.0
	var/description = ""
	var/spawntext = ""
	var/phonenumber = ""
	var/b_size = ""
	var/d_size = 0.0

	var/obj/item/clothing/ears/ears = null
	var/obj/item/clothing/head/head = null
	var/obj/item/clothing/glasses/glasses = null

	//wear_mask - mob.dm
	//back - mob.dm
	var/obj/item/clothing/suit/wear_suit = null

	var/obj/item/clothing/gloves/l_glove = null
	var/obj/item/weapon/neck = null
	var/obj/item/clothing/gloves/r_glove = null

	var/obj/item/weapon/belt = null
	var/obj/item/weapon/phone/phone = null
	var/obj/item/weapon/wallet = null

	var/obj/item/clothing/under/w_uniform = null

	var/obj/item/weapon/sock/l_sock = null
	var/obj/item/clothing/bottom/trousers = null
	var/obj/item/weapon/sock/r_sock = null

	var/obj/item/clothing/shoes/l_shoe = null
	var/obj/item/weapon/underwear/uwear = null
	var/obj/item/clothing/shoes/r_shoe = null

	var/icon/stand_icon = null
	var/icon/lying_icon = null

	var/list/body_standing = list()
	var/list/body_lying = list()

	var/mood_sprite = ""
	var/fix_dir = 0
	var/mob/dead/observer/ghost = null
	var/accessory

	var/drag_dir
	var/tucked = 1
	var/image/wet_overlay

	//Special Roles-------
	var/culprit_points = 0
	var/blood_liters = 5
	var/obj/item/weapon/bug/bugged = null
	//Parasite------------
	var/parasite_death = 0
	var/obj/item/weapon/armblade/p_blade
	var/mob/living/carbon/human/sting_victim = null
/datum/organ
	var/name = "organ"
	var/mob/living/carbon/human/owner = null

/datum/organ/external
	name = "external"
	var/icon_name = null
	var/damage_state = "00"
	var/brute_dam = 0
	var/burn_dam = 0
	var/max_damage = 0

	var/bleeding = 0
	var/bandages = 0
	var/light_bruises = 0
	var/light_burns = 0

/datum/organ/external/chest
	name = "chest"
	icon_name = "chest"
	max_damage = 150

/datum/organ/external/groin
	name = "groin"
	icon_name = "groin"
	max_damage = 115

/datum/organ/external/head
	name = "head"
	icon_name = "head"
	max_damage = 125

/datum/organ/external/l_arm
	name = "l_arm"
	icon_name = "l_arm"
	max_damage = 75

/datum/organ/external/l_foot
	name = "l_foot"
	icon_name = "l_foot"
	max_damage = 40

/datum/organ/external/l_hand
	name = "l_hand"
	icon_name = "l_hand"
	max_damage = 40

/datum/organ/external/l_leg
	name = "l_leg"
	icon_name = "l_leg"
	max_damage = 75

/datum/organ/external/r_arm
	name = "r_arm"
	icon_name = "r_arm"
	max_damage = 75

/datum/organ/external/r_foot
	name = "r_foot"
	icon_name = "r_foot"
	max_damage = 40

/datum/organ/external/r_hand
	name = "r_hand"
	icon_name = "r_hand"
	max_damage = 40

/datum/organ/external/r_leg
	name = "r_leg"
	icon_name = "r_leg"
	max_damage = 75
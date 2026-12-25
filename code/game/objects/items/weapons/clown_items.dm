/obj/item/weapon/bikehorn/attack_self(mob/user as mob)
	if (spam_flag == 0)
		spam_flag = 1
		playsound(src.loc, 'sound/effects/bikehorn.ogg', 50, 1)
		spawn(20)	spam_flag = 0
	return
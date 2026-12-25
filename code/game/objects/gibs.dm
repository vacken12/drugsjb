/proc/gibs(atom/location)
	var/obj/decal/cleanable/blood/gibs/gib = null

	// NORTH
	gib = new /obj/decal/cleanable/blood/gibs(location)
	if (gib)
		if(prob(30))	gib.icon_state = "gibup1"
		gib.streak(list(NORTH, NORTHEAST, NORTHWEST))

	// SOUTH
	gib = new /obj/decal/cleanable/blood/gibs(location)
	if (gib)
		if (prob(30))	gib.icon_state = "gibdown1"
		gib.streak(list(SOUTH, SOUTHEAST, SOUTHWEST))

	// WEST
	if (gib)
		gib = new /obj/decal/cleanable/blood/gibs(location)
		gib.streak(list(WEST, NORTHWEST, SOUTHWEST))

	// EAST
	if (gib)
		gib = new /obj/decal/cleanable/blood/gibs(location)
		gib.streak(list(EAST, NORTHEAST, SOUTHEAST))

	// RANDOM BODY
	if (gib)
		gib = new /obj/decal/cleanable/blood/gibs/body(location)
		gib.streak(alldirs)

	// RANDOM LIMBS
	for (var/i = 0, i < pick(0, 1, 2), i++)
		if (gib)
			gib = new /obj/decal/cleanable/blood/gibs/limb(location)
			gib.streak(alldirs)

	// CORE
	if (gib)	gib = new /obj/decal/cleanable/blood/gibs/core(location)

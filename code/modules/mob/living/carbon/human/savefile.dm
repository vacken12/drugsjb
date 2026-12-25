#define SAVEFILE_VERSION_MIN	2
#define SAVEFILE_VERSION_MAX	2

datum/preferences/proc/savefile_path(mob/user)
	return "data/player_saves/[copytext(user.ckey, 1, 2)]/[user.ckey]/preferences.sav"

datum/preferences/proc/savefile_save(mob/user)
	if (IsGuestKey(user.key))	return 0

	var/savefile/F = new /savefile(src.savefile_path(user))

	F["version"] << SAVEFILE_VERSION_MAX

	F["real_name"] << src.real_name
	F["gender"] << src.gender
	F["skin_tone"] << src.s_tone
	F["hair_style_name"] << src.h_style
	F["hair_color"] << src.h_color
	F["eyes_color"] << src.e_color
	F["be_syndicate"] << src.be_syndicate

	return 1

datum/preferences/proc/savefile_load(mob/user, var/silent = 1)
	if (IsGuestKey(user.key))	return 0

	var/path = savefile_path(user)

	if (!fexists(path))	return 0

	var/savefile/F = new /savefile(path)
	var/version = null
	F["version"] >> version

	if (isnull(version) || version < SAVEFILE_VERSION_MIN || version > SAVEFILE_VERSION_MAX)
		fdel(path)
		return 0

	F["real_name"] >> src.real_name
	F["gender"] >> src.gender
	F["skin_tone"] >> src.s_tone
	F["hair_style_name"] >> src.h_style
	F["hair_color"] >> src.h_color
	if(!src.h_color)
		src.h_color = rgb(F["hair_red"],F["hair_green"],F["hair_blue"])
		if(!src.h_color)	src.h_color = "#000000"
		F["hair_color"] << src.h_color
	F["eyes_color"] >> src.e_color
	if(!src.e_color)
		src.e_color = rgb(F["eyes_red"],F["eyes_green"],F["eyes_blue"])
		if(!src.e_color)	src.e_color = "#000000"
		F["eyes_color"] << src.e_color
	F["be_syndicate"] >> src.be_syndicate
	return 1

#undef SAVEFILE_VERSION_MAX
#undef SAVEFILE_VERSION_MIN
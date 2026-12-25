var/global
	obj/overlay/plmaster = null
	obj/overlay/slmaster = null

	list/machines = list()
	list/processing_items = list()

var
	diary = null
	game_version = "JB High"
	subtitle = "The Final Exam"

	going = 0.0
	master_mode = "culprit"
	ooc_allowed = 1
	abandon_allowed = 1

	list/admin_log = list (  )
	list/admins = list(  )

	list/newplayer_start = list()
	list/latejoin = list()
	list/distrust_spawn = list()
	list/scouncil_spawn = list()
	list/delinqns_spawn = list()
	list/pooldays_spawn = list()
	list/student_spawn = list()
	list/teacher_spawn = list()
	list/cardinal = list(NORTH, SOUTH, EAST, WEST)
	list/alldirs  = list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)

	datum/configuration/config = null
	datum/clock/clock = null

	Debug = 0

	rules = null
	const/INFINITY = 1e31
	const/MAX_MESSAGE_LEN = 1024
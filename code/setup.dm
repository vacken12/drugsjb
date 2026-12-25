#define T0C 273.15					// 0degC
#define T20C 293.15					// 20degC
#define GRAB_DELAY 20

//FLAGS BITMASK
#define ONBACK 1			// can be put in back slot
#define TABLEPASS 2			// can pass by a table or rack
#define USEDELAY 16			// 1 second extra delay on use
#define ONBELT 128			// can be put in belt slot //
#define FPRINT 256			// takes a fingerprint
#define ON_BORDER 512		// item has priority to check when entering or leaving
#define SOCK 1024			// sock
#define HAND 2048			// ring/glove
#define UNDERWEAR 4096		// PANTSU

#define OPENCONTAINER	4096	// is an open container for chemistry purposes

// bitflags for clothing parts
#define HEAD			1
#define UPPER_TORSO		2
#define LOWER_TORSO		4
#define LEGS			8
#define FEET			16
#define ARMS			32
#define HANDS			64

//ITEM INVENTORY SLOT BITMASKS
#define SLOT_OCLOTHING 1
#define SLOT_UNIFORM 2
#define SLOT_TROUSERS 4
#define SLOT_EYES 8
#define SLOT_EARS 16
#define SLOT_FACE 32
#define SLOT_HEAD 64
#define SLOT_SOCK 128
#define SLOT_SHOE 256
#define SLOT_BELT 512
#define SLOT_UNDY 1024
#define SLOT_NECK 2048
#define SLOT_HAND 4096


/* Lighting */
#define LIGHTING_INTERVAL 5 // frequency, in 1/10ths of a second, of the lighting process

#define LIGHTING_FALLOFF 1 // type of falloff to use for lighting; 1 for circular, 2 for square
#define LIGHTING_LAMBERTIAN 1 // use lambertian shading for light sources
#define LIGHTING_HEIGHT 1 // height off the ground of light sources on the pseudo-z-axis, you should probably leave this alone
#define LIGHTING_TRANSITIONS 1 // smooth, animated transitions

#define LIGHTING_RESOLUTION 1 // resolution of the lighting overlays, powers of 2 only, max of 32
#define LIGHTING_LAYER 10 // drawing layer for lighting overlays
#define LIGHTING_ICON 'icons/effects/lighting_overlay.dmi' // icon used for lighting shading effects

#define LIGHT_COLOR_RED "#FF6666"
#define LIGHT_COLOR_GREEN "#66AA66"
#define LIGHT_COLOR_BLUE "#6699FF"
#define LIGHT_COLOR_YELLOW "#FFCA7C"

#define CLAMP01(x) Clamp(x, 0, 1)
/*----------*/

/* Invisibility */
#define SEE_INVISIBLE_MINIMUM 5
#define SEE_INVISIBLE_OBSERVER_NOLIGHTING 15
#define SEE_INVISIBLE_LIVING 25
#define SEE_INVISIBLE_OBSERVER 60

#define INVISIBILITY_VIS 0
#define INVISIBILITY_LIGHTING 20
#define INVISIBILITY_INVIS 28
#define INVISIBILITY_AO_ONI 30
#define INVISIBILITY_OBSERVER 40
#define INVISIBILITY_GREYNOISE 61
/* ------------ */

/* Text Colours */
#define SRED "<span class='alert'>"
#define SBLU "<span class='notice'>"
#define SMAG "<span class='self'>"
#define SGRN "<span class='green'>"
#define SCYA "<span class='cold'>"
#define SSEX "<span class='hscene'>"
#define SGRE "<span class='grey'>"
#define _S "</span>"
/*--------------*/

/* Sound Channels */
#define C_LOBBY 1
#define C_AMBIENCE 2
#define C_GREY 3
#define C_UI 11
#define C_COMBAT 15
#define C_ADMIN 17
#define C_RINGTONE 18
#define C_STAIRS 40
#define C_SUMMER 50
#define C_POWERS 55
#define C_DENPA 666
/*----------------*/
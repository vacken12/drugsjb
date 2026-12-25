/obj/item/weapon/sim_card
	name = "local SIM card"
	icon = 'icons/obj/JB_phones.dmi'
	icon_state = "simcard0"
	desc = "Faculty requires you to use these microchips forcefully connected to JB High's local network."
	hitsound = list('sound/jbsounds/atk_card1.ogg','sound/jbsounds/atk_card2.ogg')
	dropsound = list('sound/jbsounds/drop_tiny.ogg')
	var/number = ""
	var/list/numbers = list()
	var/list/chats = list()
	var/call_attempts = 0.0
	var/obj/item/weapon/phone/cphone = null

	New()
		..()
		icon_state = "simcard[rand(0,5)]"
		var/try_again = 1
		while(try_again)
			var/X = "[rand(100,999)][rand(100,999)][rand(100,999)]"
			if(!locate(X))
				try_again = 0
				number = X
				tag = X
				break

/obj/item/weapon/sim_card/process()
	call_attempts++
	shake_animation(src)
	if(cphone)
		shake_animation(cphone)
		var/SFILE = 'sound/jbsounds/phone_beep_bad.ogg'
		if(cphone.ringer == 1)		SFILE = 'sound/jbsounds/phone_vibrate.ogg'
		else if(cphone.ringer == 2)	SFILE = cphone.ringtone
		playsound(get_turf(src), SFILE, (SFILE == 'sound/jbsounds/phone_beep_bad.ogg' ? 0 : 70), 0, rt=1)

		var/mob/M = locate(/mob/living/carbon/human) in get_turf(cphone)
		if(M && M.client && call_attempts % 2 == 0)	M.client.shake(rand(-1,1),rand(-1,1))

	if(call_attempts >= 16)
		var/obj/item/weapon/sim_card/P = null
		if(src.cphone)	P = locate(src.cphone.calldby)

		src.cphone.calldby = ""
		src.call_attempts = 0.0
		processing_items.Remove(src)
		playsound(get_turf(src), 'sound/jbsounds/phone_beep_bad.ogg', 0, 0, rt=1)

		if(cphone)
			var/mob/M = locate(/mob/living/carbon/human) in get_turf(cphone)
			if(M)
				M << "[SMAG]My [chaticon(cphone, 1)] stopped buzzing.[_S]"
				if(winget(M, "phone", "is-visible") == "true")	cphone.update_phone_ui(M)
		if(P.cphone && ishuman(P.cphone.loc))	P.cphone.drop_call(P.cphone.loc, "FAIL")

/obj/item/weapon/phone
	name = "phone"
	icon = 'icons/obj/JB_phones.dmi'
	icon_state = "phone_closed"
	desc = "Take this out when most inopportune."
	item_state = "phone_closed"
	w_class = 2.0
	hitsound = list('sound/jbsounds/atk_hard1.ogg','sound/jbsounds/atk_hard2.ogg','sound/jbsounds/atk_hard3.ogg')
	var/colour = "phone"
	var/obj/item/weapon/sim_card/scard = null
	var/texting = ""
	var/calling = ""
	var/calldby = ""
	var/open = 0.0
	var/curr_screen = -1
	var/speaker = 0.0
	var/ringer = 2.0
	var/bg = 'icons/phone/phone.png'
	var/ringtone  = 'sound/jbsounds/phone_ringtone1.ogg'
	var/last_sound = 0.0

	New()
		..()
		scard = new/obj/item/weapon/sim_card(src)
		scard.cphone = src
		colour = pick("phone","pink","black","redblack","green","blue","kuro","white","tan","whitepink")
		ringtone = pick('sound/jbsounds/phone_ringtone1.ogg','sound/jbsounds/phone_ringtone2.ogg','sound/jbsounds/phone_ringtone3.ogg')
		switch(colour)
			if("pink")	bg = 'icons/phone/pink.png'
			if("black")	bg = 'icons/phone/black.png'
			if("redblack")	bg = 'icons/phone/redblack.png'
			if("green")	bg = 'icons/phone/green.png'
			if("blue")	bg = 'icons/phone/blue.png'
			if("kuro")	bg = 'icons/phone/kuro.png'
			if("white")	bg = 'icons/phone/white.png'
			if("tan")	bg = 'icons/phone/tan.png'
			if("whitepink")	bg = 'icons/phone/whitepink.png'
		src.icon_state = "[colour]_closed"

/obj/item/weapon/phone/MouseDrop(obj/over_object as obj)
	if (ishuman(usr))
		var/mob/living/carbon/human/M = usr
		if (!istype(over_object, /obj/screen))	return ..()
		if (!M.restrained() && !M.stat && src.loc == M && scard)
			if(src.calling)
				M << "[SMAG]That's stupid.[_S]"
				return
			var/obj/item/weapon/sim_card/I = scard
			if( (over_object.name == "Holding (Right)" && !M.r_hand && src == M.l_hand) || \
				(over_object.name == "Holding (Left)"  && !M.l_hand && src == M.r_hand))
				src.scard = null
				I.cphone = null
				I.loc = M
				I.layer = 20
				M << "[SRED]You take [chaticon(I)] out of [chaticon(src)].[_S]"
				playsound(M.loc, 'sound/jbsounds/drop_verylight.ogg', 80, 1)
				if		(src == M.l_hand)	M.r_hand = I
				else if	(src == M.r_hand)	M.l_hand = I
				if(winget(M, "phone", "is-visible") == "true")	update_phone_ui(M)
			else return
			M.update_clothing()
			return
	return

/obj/item/weapon/phone/attackby(obj/item/I as obj, mob/user as mob)
	if(istype(I,/obj/item/weapon/sim_card) && !src.scard)
		user << "[SBLU]You insert [chaticon(I)] into [chaticon(src)].[_S]"
		user.drop_from_slot(I)
		I.loc = src
		src.scard = I
		playsound(src.loc, 'sound/jbsounds/pickup.ogg', 40, 1)
		var/obj/item/weapon/sim_card/S = I
		S.cphone = src
		if(winget(user, "phone", "is-visible") == "true")	update_phone_ui(user)
		return
	..()

/obj/item/weapon/phone/attack_self(mob/user as mob)
	if(!open)
		open = 1
		user.visible_message("[SBLU][chaticon(user)] opens [chaticon(src)].[_S]","[SGRN]You open [chaticon(src)].[_S]")
		src.icon_state = "[colour]_open"
		src.item_state = "phone_open"
		src.w_class = 3.0
		user.update_clothing()
		playsound(src.loc, 'sound/jbsounds/phone_open.ogg', 70, 1)
		return

	if(winget(usr, "phone", "is-visible") == "true")
		user << browse(null, "window=phone")
		user.visible_message("[SRED][chaticon(user)] closes [chaticon(src)].[_S]","[SGRN]You close [chaticon(src)].[_S]")
		src.icon_state = "[colour]_closed"
		src.item_state = "phone_closed"
		src.w_class = 2.0
		open = 0
		if(calling)	drop_call(user, "HANG")
		user.update_clothing()
		playsound(src.loc, 'sound/jbsounds/phone_close.ogg', 70, 1)
	else
		update_phone_ui(user)

/obj/item/weapon/phone/dropped(mob/user)
	if(user && user.client)	if(winget(user, "phone", "is-visible") == "true")	user << browse(null, "window=phone")

/obj/item/weapon/phone/proc/speak_into(mob/user as mob, text)
	if(!calling)	return

	var/obj/item/weapon/sim_card/S = locate(calling)

	if(S && src.scard && S.cphone && S.cphone.calling == src.scard.number && user && text)
		var/range = (!S.cphone.speaker ? 1 : 7)
		if(get_dist(src, user) >= 1)	text = stars(text, 90)

		var/G = user.gender == MALE ? "male" : "female"
		if(user.disguised_as_kumakuro())	G = "beary"
		else if(user.hiding_identity())		G = "mysterious"

		for(var/mob/M in view(range,get_turf(S.cphone)))
			if(M == user)	continue
			M << "\icon[S.cphone] <B>A [G] voice</B> says, \"[text]\""
			M << sound('sound/jbsounds/phone_talk.ogg', volume=50)

/obj/item/weapon/phone/proc/drop_call(mob/user as mob, var/reason)
	var/obj/item/weapon/sim_card/O = locate(calling)

	src.calldby = ""
	src.calling = ""
	src.curr_screen = "-1"
	if(winget(user, "phone", "is-visible") == "true")	update_phone_ui(user)
	if(reason == "FAIL")	user << "[chaticon(src)] buzzes, \"[SRED]CALL FAILED[_S]\""
	else 					user << "[chaticon(src)] buzzes, \"[SRED]ENDED CALL[_S]\""
	user << sound('sound/jbsounds/phone_dropcall.ogg', volume=80)

	if(O)
		if(O.cphone && !O.cphone.calling && !O.cphone.calldby)	return

		var/msg = "[chaticon(O.cphone)] buzzes, \"[SRED]CALL ENDED[_S]\""
		var/fail = 0
		O.call_attempts = 0
		if((O in processing_items))
			processing_items.Remove(O)
			msg = "[SMAG]My [chaticon(O.cphone, 1)] stopped buzzing.[_S]"
			fail = 1
			playsound(get_turf(O), 'sound/jbsounds/phone_beep_bad.ogg', 0, 0, rt=1)

		if(O.cphone)
			O.cphone.calldby = ""
			O.cphone.calling = ""
			if(!fail)
				O.cphone.curr_screen = "-1"
				if(ishuman(O.cphone.loc) && winget(O.cphone.loc, "phone", "is-visible") == "true")	O.cphone.update_phone_ui(O.cphone.loc)
			O.cphone.loc << msg
			O.cphone.loc << sound('sound/jbsounds/phone_dropcall.ogg', volume=80)


/obj/item/weapon/phone/proc/update_phone_ui(mob/user as mob)
	var/has_sim_card = scard ? 1 : 0
	var/numberslist
	var/cancalllist
	var/chatslist
	var/X = "..."
	var/Z = "CALL"


	if(scard)
		if(scard.numbers.len)
			for(var/A in scard.numbers)
				numberslist += "<A onclick='s(3); c([A]); u(1);'>[copytext(A,1,4)]-[copytext(A,4,7)]-[copytext(A,7)]</A><BR>"
				cancalllist += "<A onclick='s(5); t([A]); u(1);'>[copytext(A,1,4)]-[copytext(A,4,7)]-[copytext(A,7)]</A><BR>"
		if(scard.chats.len && curr_screen == "3" && texting)
			for(var/A in scard.chats)
				if(A != texting)	continue
				chatslist += scard.chats[texting]
				break
		if(calling)X = "CALL#[copytext(calling,1,4)]-[copytext(calling,4,7)]-[copytext(calling,7)]"
		else if(texting)		X = "CHAT#[copytext(texting,1,4)]-[copytext(texting,4,7)]-[copytext(texting,7)]"
		else			X = "[copytext(scard.number,1,4)]-[copytext(scard.number,4,7)]-[copytext(scard.number,7)]"
		if(src.calldby)	Z = "ACCEPT CALL"

	user << browse_rsc(bg, "bg.png")
	var/t = ""
	t += {"
<HTML>
	<HEAD>
		<STYLE>
			body{font-size:14px;background-color:black; color:#1E2A08; background:url(\'bg.png\'); background-repeat: no-repeat; }
			* { margin:0; padding:0; font-weight:bold;font-family:'Courier New',monospace; }
			textarea { border:none; background: transparent; border-top:1px solid black; width:100%; resize: none; display:none;
			position: absolute; top: 290px;  scrollbar-width: none; scrollbar-height: none; }
			textarea:focus { outline:none; }
			a { cursor:pointer; }
			a:hover { color:#C7F0D8; }
			#a { background-color:#43523D; width:260px; height:320px; position:absolute; left:5px; top:22px; }
			#c { max-width:260px;; max-height: 275px; overflow-y: auto; scrollbar-width: none; scrollbar-height: none; }
			#d { width:100%; color:#43523D; background-color:#1E2A08; }
			#d a { color:#43523D; }
			#d a:hover { color:C7F0D8; }
			#e { float:right; }
			#t { position:absolute; top:394px; left: 40px; }
			table { border-spacing: 2 8px; }
			td { width:60px; height: 32px; color:white; cursor:pointer; }
			hr { border:none; height:1px; width:100%; background-color:#1E2A08; margin: 4px 0px 4px 0px;  }
			input { display:none; border: none; border-top: 1px solid #1E2A08; border-bottom: 1px solid #1E2A08; background: transparent; \
			width:100%; text-align:center; }
			input:focus { outline: none; }
			html::-webkit-scrollbar { width: 0px; }
		</STYLE>
	</HEAD>
	<BODY>
		<DIV id="a">
			<DIV id="b"></DIV>
			<DIV id="c"></DIV>
			<TEXTAREA type="text" id="i" autocomplete="off"></TEXTAREA>
			<INPUT type="text" id="N" autocomplete="off">
		</DIV>

		<DIV id="t">
			<TABLE>
				<TR><TD onclick="pressKey('Numpad7')"></TD><TD onclick="pressKey('Numpad8')"></TD><TD onclick="pressKey('Numpad9')"></TD></TR>
				<TR><TD onclick="pressKey('Numpad4')"></TD><TD onclick="pressKey('Numpad5')"></TD><TD onclick="pressKey('Numpad6')"></TD></TR>
				<TR><TD onclick="pressKey('Numpad1')"></TD><TD onclick="pressKey('Numpad2')"></TD><TD onclick="pressKey('Numpad3')"></TD></TR>
				<TR>
					<TD onclick="pressKey('NumpadMultiply')"></TD>
					<TD onclick="pressKey('Numpad0')"></TD>
					<TD onclick="pressKey('NumpadDivide')"></TD>
				</TR>
			</TABLE>
		</DIV>

		<SCRIPT type="text/javascript">
const input = document.getElementById("i");
const numba = document.getElementById("N");
const chatz = document.getElementById("c");
const a = document.getElementById("b");
const keys = {
	"0": \[" "\],

	"1": \["p", "q", "r", "s"\],
	"2": \["t", "u", "v"\],
	"3": \["w", "x", "y", "z"\],

	"4": \["g", "h", "i"\],
	"5": \["j", "k", "l"\],
	"6": \["m", "n", "o"\],

	"7": \[".", ",", "?", "!", "'"\],
	"8": \["a", "b", "c"\],
	"9": \["d", "e", "f"\]
};

let mode = "u";
let lastNumber = null;
let lastIndex = 0;
let lastPosition = -1;
let timer = null;

input.addEventListener("paste", function(e)	{	e.preventDefault();	}	);
input.addEventListener("drop", function(e)	{	e.preventDefault();	}	);
input.addEventListener("beforeinput", function(e)	{
	if ( e.inputType === "insertText" || e.inputType === "insertCompositionText" || e.inputType === "insertFromPaste" ) { e.preventDefault(); }
});

input.addEventListener("keydown", function(e) {
	if (e.code === "NumpadMultiply" || e.key === "*" || e.key === "Enter") {
		e.preventDefault();
		clearTimeout(timer);
		lastNumber = null;
		lastPosition = -1;

		if(input.value.trim() != "")	{	sendMessage(input.value.trim()); input.value = "";	}
		return;
	}

	if (e.code === "NumpadDivide" || e.key === "#") {
		e.preventDefault();
		clearTimeout(timer);
		lastNumber = null;
		lastPosition = -1;

		if (mode === "u")		{	mode = "U";	}
		else if (mode === "U")	{	mode = "n";	}
		else					{	mode = "u";	}
		return;
	}

	if (e.key === "Backspace") {
		clearTimeout(timer);
		lastNumber = null;
		lastPosition = -1;
		return;
	}

	if (!/^Numpad\[0-9*\]$/.test(e.code)) {	e.preventDefault();	return;		}

	e.preventDefault();
	const number = e.code.replace("Numpad", "");
	clearTimeout(timer);

	if (mode === "n") {
		let cursorPosition = input.selectionStart;
		input.value = input.value.substring(0, cursorPosition) + number + input.value.substring(cursorPosition);

		cursorPosition++;
		input.setSelectionRange(cursorPosition,cursorPosition);
		lastNumber = null;
		lastPosition = -1;
		return;
	}

	if ( number === lastNumber && lastPosition !== -1 ) {
		lastIndex++;
		if (lastIndex >= keys\[number\].length) {	lastIndex = 0;	}

		let letter = keys\[number\]\[lastIndex\];
		if (mode === "U") { letter = letter.toUpperCase(); }
		let text = input.value;

		input.value = text.substring(0, lastPosition) + letter + text.substring(lastPosition + 1);
		input.focus();
		input.setSelectionRange(lastPosition, lastPosition + 1);
	} else {
		lastNumber = number;
		lastIndex = 0;

		let letter = keys\[number\]\[0\];
		if (mode === "U") { letter = letter.toUpperCase(); }

		input.value += letter;
		lastPosition = input.value.length - 1;
		input.focus();
		input.setSelectionRange(lastPosition, lastPosition + 1);
	}

	timer = setTimeout(function() {
		input.setSelectionRange(input.value.length, input.value.length);
		lastNumber = null;
		lastPosition = -1;
	}, 500);
});

numba.addEventListener("keydown", function(e) {
	if ((e.key === "Enter" || e.code === "NumpadMultiply"|| e.key === "*") && numba.value.trim() != "")	{
		enterNumber(numba.value.trim());
		numba.value = "";
		return;
	}

	if (e.key === "Backspace" || e.key === "Delete" || e.key === "ArrowLeft" || e.key === "ArrowRight" ) {	return;	}
	if (!/^Numpad\[0-9\]$/.test(e.code)) {	e.preventDefault();	return;	}

	e.preventDefault();

	let number = e.code.replace("Numpad", "");

	switch (number) {
		case "7": number = "1"; break;
		case "8": number = "2"; break;
		case "9": number = "3"; break;
		case "1": number = "7"; break;
		case "2": number = "8"; break;
		case "3": number = "9"; break;
	}

	let numbers = numba.value.split("-").join("");

	if (numbers.length >= 9) return;

	numbers += number;

	let formatted = numbers;

	if (numbers.length > 3) { formatted = numbers.substring(0, 3) + "-" + numbers.substring(3); }
	if (numbers.length > 6) { formatted = numbers.substring(0, 3) + "-" + numbers.substring(3, 6) + "-" + numbers.substring(6); }
	numba.value = formatted;

});

numba.addEventListener("input", function() {
	let numbers = numba.value.replace(/\\D/g, "");
	numbers = numbers.substring(0, 9);
	let formatted = numbers;
	if (numbers.length > 3) { formatted = numbers.substring(0, 3) + "-" + numbers.substring(3); }
	if (numbers.length > 6) { formatted = numbers.substring(0, 3) + "-" + numbers.substring(3, 6) + "-" + numbers.substring(6); }
	numba.value = formatted;
});

numba.addEventListener("paste", function(e) {	e.preventDefault();	});

function pressKey(code) {
	let key;
	let curr;
	if (getComputedStyle(numba).display !== "none") { curr = numba; }
	else if (getComputedStyle(input).display !== "none") { curr = input; }
	curr.focus();
	if (code.startsWith("Numpad")) { key = code.replace("Numpad", ""); }
	curr.dispatchEvent( new KeyboardEvent("keydown", { key: key, code: code, bubbles: true }) );
}

function sendMessage(n) {
	window.location.href = "byond://?src=\ref[src]&use=message&text=" + encodeURIComponent(n);
}

function enterNumber(n) {
	n = n.split("-").join("");
	window.location.href = "byond://?src=\ref[src]&addnumber=" + String(n);
}

function u(n) {
	window.location.href = "byond://?src=\ref[src]&update=" + String(n);
}

function c(n) {
	window.location.href = "byond://?src=\ref[src]&texting=" + String(n);
}

function t(n) {
	window.location.href = "byond://?src=\ref[src]&calling=" + String(n);
}

function speaker_toggle() {
	window.location.href = "byond://?src=\ref[src]&speaker_toggle=1";
}

function toggle_ringer() {
	window.location.href = "byond://?src=\ref[src]&toggle_ringer=1";
}

function camera() {
	window.location.href = "byond://?src=\ref[src]&camera=1";
}

function drop_call() {
	window.location.href = "byond://?src=\ref[src]&drop_call=1";
}

function del(n) {
	window.location.href = "byond://?src=\ref[src]&del=" + String(n);
}

function s(t) {
	input.style.display = "none";
	input.value = "";
	numba.style.display = "none";
	numba.value = "";
	chatz.style.display = "none";
	switch (t) {

		case 1:
			if(![has_sim_card]) {
			a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(0)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE INSERT A SIM CARD\
<CENTER>";
			} else {
			a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(0)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE ENTER #\
</CENTER><BR>";
numba.style.display = "block";
			}
			break;

		case 2:

			if(![has_sim_card]) {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(-1)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE INSERT A SIM CARD\
<CENTER>";
			} else if([length(numberslist)]) {
			a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(0)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
[numberslist]\
</CENTER>";
			} else {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(-1)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
YOU HAVE NO FRIENDS\
<CENTER>";
			}
			break;




		case 3:
			if(![has_sim_card]) {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(2); c(0);'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE INSERT A SIM CARD\
<CENTER>";
			} else {
			a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(2); c(0);'>BACK</A> <A onclick='del([texting]); u(1);'> DEL</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV>"
			input.style.display = "block";
			chatz.style.display = "block";
			chatz.innerHTML = "[chatslist]";
			input.focus();
			}
			break;



		case 4:
			if(![has_sim_card]) {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(-1)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE INSERT A SIM CARD\
<CENTER>";
			} else if([length(calldby)] && [length(calldby)]) {
			window.location.href = "byond://?src=\ref[src]&accept_call=1";
			} else if([length(calling)]) {
			s(5);
			} else if([length(cancalllist)]) {
			a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(-1)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
[cancalllist]\
</CENTER>";
			} else {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(-1)'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
YOU HAVE NO FRIENDS\
<CENTER>";
			}
			break;



		case 5:
			if(![has_sim_card]) {
a.innerHTML = "\
<DIV id='d'>\
<A onclick='s(4); c(0);'>BACK</A>\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
PLEASE INSERT A SIM CARD\
<CENTER>";
			} else {
			a.innerHTML = "\
<DIV id='d'>\
&nbsp;\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
ON CALL<BR><BR><HR><BR>\
<A onclick='drop_call();'>DROP</A><BR><BR><HR><BR>\
<A onclick='speaker_toggle();'>SPEAKER</A><BR><BR><HR>\
</CENTER>"
			}
			break;

		default:
			a.innerHTML = "\
<DIV id='d'>\
&nbsp;\
<SPAN id='e'>[X]</SPAN>\
</DIV><BR>\
<CENTER>\
<A onclick='s(1)'>ADD #</A><BR><HR>\
<A onclick='s(2)'>TEXT</A><BR><HR>\
<A onclick='s(4)'>[Z]</A><BR><HR>\
<A onclick='toggle_ringer()'>RINGER</A><BR><HR>\
<A onclick='camera()'>CAMERA</A>\
</CENTER>\
<BR>"
			break;
	}
	window.location.href = "byond://?src=\ref[src]&screen=" + String(t);
}
		s([curr_screen]);
		</SCRIPT>
	</BODY>
</HTML>
	"}

	user << browse(t, "window=phone;size=270x560;can_resize=0;")
	onclose(user, "phone")

/obj/item/weapon/phone/Topic(href, href_list[])
	..()

	if(!usr)	return
	if(usr.stat || usr.paralysis || !(src in usr) || get_dist(src,usr) > 1 || (usr.blinded && isturf(usr.loc)) )
		usr << browse(null, "window=phone")
		return

	if(href_list["use"])
		var/message = href_list["text"]
		if(message && scard)
			scard.chats[texting] += "[copytext(scard.number, 1, 4)]: [message]<BR>"
			src.update_phone_ui(usr)
			usr.visible_message("[chaticon(usr)] types on [his(usr)] [chaticon(src, 1)].")
			playsound(get_turf(usr), "phone_typing", 50)

			var/obj/item/weapon/sim_card/O = locate(texting)
			if(O && istype(O))
				O.chats[scard.number] += "[copytext(scard.number, 1, 4)]: [message]<BR>"
				if(!(scard.number in O.numbers))	O.numbers += scard.number
				var/mob/M = locate(/mob/living/carbon/human) in get_turf(O.cphone)

				if(istype(O.loc,src.type) && M)
					var/msg = ""
					if(winget(M, "phone", "is-visible") == "true")
						if(O.cphone.curr_screen != "3")	O.cphone.update_phone_ui(M)
						else if(O.cphone.texting == src.scard.number)	msg = message
					if(O.cphone.ringer)
						var/SFILE = 'sound/jbsounds/phone_vibrate.ogg'
						if(O.cphone.ringer == 2)	SFILE = 'sound/jbsounds/phone_msg.ogg'
						M.loc << sound(SFILE, volume=80)
						M.loc << "[chaticon(O.cphone)] buzzes, \"MESSAGE FROM [copytext(scard.number, 1, 4)][msg?": [msg]":""]\""

	if(href_list["addnumber"])
		if(!usr || !ismob(usr))	return
		var/msg = href_list["addnumber"]
		if(msg)
			if(!locate(msg))
				usr << "[chaticon(src)] buzzes, \"[SRED]INCORRECT OR NONEXISTANT NUMBER[_S]\""
				usr << sound('sound/jbsounds/phone_beep_bad.ogg', volume=80)
			else
				if(msg == src.scard.number)
					usr << "[chaticon(src)] buzzes, \"[SRED]THIS IS YOUR NUMBER[_S]\""
					usr << sound('sound/jbsounds/phone_beep_bad.ogg', volume=80)
					usr << "[SMAG][pick("Now why did I try that?","Huh, they thought of everything with these LSIM cards.","I really need \
friends.","I'm getting desperate at this point.","Worth the try.","That's my number, what am I doing?!")][_S]"
					return
				if(msg in src.scard.numbers)
					usr << "[chaticon(src)] buzzes, \"[SRED]NUMBER ALREADY IN SYSTEM[_S]\""
					usr << sound('sound/jbsounds/phone_beep_bad.ogg', volume=80)
					return
				src.scard.numbers += msg
				src.update_phone_ui(usr)
				usr.visible_message("[chaticon(usr)] types on [his(usr)] [chaticon(src, 1)].",\
				"[chaticon(src)] beeps, \"[SBLU]ADDED [copytext(msg,1,4)]-[copytext(msg,4,7)]-[copytext(msg,7)][_S]\"")
				playsound(get_turf(usr), "phone_typing", 50)

	if(href_list["texting"])
		var/msg = href_list["texting"]
		if(msg)
			if(msg == "0")	msg = null
			src.texting = msg
			if(!texting && usr)	src.update_phone_ui(usr)

	if(href_list["del"])
		var/num = href_list["del"]
		if(num && scard && scard.chats.len && scard.chats.Find(num))	scard.chats[num] = "-CHAT EXPUNGED OR DELETED-<BR>"

	if(href_list["calling"])
		var/msg = href_list["calling"]
		if(msg)
			if(msg && scard)
				var/obj/item/weapon/sim_card/O = locate(msg)
				if(msg == "0")	msg = ""
				if(O && O.cphone)
					if( (O.cphone.calling && O.cphone.calling != scard.number) || (O.cphone.calldby && O.cphone.calldby != scard.number) )
						if(usr)
							usr << sound('sound/jbsounds/phone_callbusy.ogg', volume=80)
							usr << "[chaticon(src)] beeps, \"NUMBER IS BUSY\""
						src.curr_screen = "4"
						src.calling = ""
					else if(!O.cphone.calldby && !O.cphone.calling)
						processing_items.Add(O)
						src.calling = msg
						if(usr)	usr.visible_message("[chaticon(usr)] puts [chaticon(src)] against [his(usr)] ear.")
						O.cphone.calldby = scard.number
						if(O.cphone.curr_screen == "4")	O.cphone.curr_screen = "-1"

						var/mob/M = locate(/mob/living/carbon/human) in get_turf(O.cphone)
						if(M)
							if(winget(M, "phone", "is-visible") == "true")	O.cphone.update_phone_ui(M)
							M << "[SMAG]My [chaticon(O.cphone, 1)] started buzzing.[_S]"
				else
					if(usr)
						usr << sound('sound/jbsounds/phone_callbusy.ogg', volume=80)
						usr << "[chaticon(src)] buzzes, \"[SRED]CALL FAILED[_S]\""
					src.curr_screen = "4"
					src.calling = ""

			if(ishuman(src.loc))	src.update_phone_ui(src.loc)

	if(href_list["accept_call"])
		if(!src.calldby)	return
		if(scard && (scard in processing_items))	processing_items.Remove(scard)
		scard.call_attempts = 0
		src.calling = src.calldby
		src.calldby = ""
		if(ishuman(src.loc))
			if(src.loc)	src.loc.visible_message("[chaticon(usr)] puts [chaticon(src)] against [his(usr)] ear.",\
			"[chaticon(src)] beeps, \"[SBLU]CALL ACCEPTED[_S]\"")
			if(scard)	playsound(get_turf(src), 'sound/jbsounds/phone_beep_bad.ogg', 0, 0, rt=1)
			src.curr_screen = "5"
			if(winget(src.loc, "phone", "is-visible") == "true")	src.update_phone_ui(src.loc)

		var/obj/item/weapon/sim_card/O = locate(calling)
		if(O && O.cphone && ishuman(O.loc.loc))	O.loc.loc << "[chaticon(O.cphone)] beeps, \"[SBLU]CALL ACCEPTED[_S]\""

	if(href_list["toggle_ringer"])
		ringer--
		if(ringer < 0.0)	ringer = 2.0

		switch(ringer)
			if(0.0)	usr << "[chaticon(src)] beeps, \"PHONE NOW IN <B>SILENT MODE</B>\""
			if(1.0)
				usr << "[chaticon(src)] beeps, \"RINGER NOW <B>VIBRATING</B>\""
				if(scard && (scard in processing_items))	return
				usr << sound('sound/jbsounds/phone_vibrate.ogg', volume=80)
			if(2.0)
				usr << "[chaticon(src)] beeps, \"RINGER NOW <B>ON</B>\""
				usr << sound('sound/jbsounds/phone_beep_good.ogg', volume=80)

	if(href_list["camera"])
		if(ishuman(usr) && usr.last_special <= world.time)
			if(isturf(usr.loc))	new/obj/overlay/flash(usr.loc)
			usr.last_special = world.time + 60
			usr.visible_message("[chaticon(usr)] takes a picture with [his(usr)] [chaticon(src, 1)]!")

	if(href_list["drop_call"])
		src.drop_call(usr, "HANG")

	if(href_list["speaker_toggle"])
		src.speaker = !src.speaker
		if(ishuman(src.loc))	src.loc << "[chaticon(src)] beeps, \"SPEAKER MODE <B>[speaker ? "ON" : "OFF"]</B>\""

	if(href_list["screen"])
		var/msg = href_list["screen"]
		if(msg)	src.curr_screen = msg

		if(last_sound <= world.time)
			last_sound = world.time + 3
			playsound(get_turf(usr), 'sound/jbsounds/phone_click.ogg', 100)


	if(href_list["update"])
		if(usr)	src.update_phone_ui(usr)

/obj/overlay/flash
	light_power = 4
	light_range = 3
	light_color = "#FFFFFF"
	New()
		playsound(src.loc, 'sound/jbsounds/phone_camera.ogg', 80)
		..()
		spawn(6)	del(src)
# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "renice" (LPIC-1 103.6): renice -n N -p PID, several PIDs, failed lowering, top r. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work. Students have no sudo: only raising niceness.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# The processes are small scripts in the sandbox, started detached (setsid) when a step is shown.
# They stop by themselves after a time limit, so nothing keeps running if the student leaves.
MISSION_TITLE="Veikiančio proceso prioritetas: renice"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=30

# Sandbox: $1 -- sandbox folder (~/practice/renice), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Video encoder: uses a whole CPU core (stops after 20 minutes).\nend=$((SECONDS + 1200))\nwhile ((SECONDS < end)); do :; done\n' > "$d/video-encode"
	printf '#!/bin/bash\n# Thumbnail maker that waits (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/thumb-gen"
	printf '#!/bin/bash\n# Log indexer: uses a whole CPU core (stops after 20 minutes).\nend=$((SECONDS + 1200))\nwhile ((SECONDS < end)); do :; done\n' > "$d/log-index"
	chmod +x "$d/video-encode" "$d/thumb-gen" "$d/log-index"
}

# _daemon NAME [NICE]: start the sandbox script NAME detached (with niceness NICE), unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid nice -n "${2:-0}" "./$1" > /dev/null 2>&1 &); }
# _ni NAME: niceness of every student's process NAME, one per line (empty if none runs).
_ni() { local p; for p in $(pgrep -u "$USER" -x "$1"); do ps -o ni= -p "$p" | tr -d ' '; done; }

mission_learned() {
	printf '%s\t%s\n' \
		"renice -n 15 -p 2412" "nustato procesui NI 15" \
		"renice -n 19 -p 2412 2413" "keli procesai viena komanda" \
		"sudo renice -n 0 -p 2412" "sumažinti NI -- tik su sudo" \
		"top, r, PID, reikšmė" "tas pats programoje top"
}

t1_text() {
	_daemon video-encode
	lc_say "Serveris lėtas: video-encode užima visą procesoriaus branduolį. Jo stabdyti negalima, vaizdo įrašas turi būti baigtas."
	lc_goal "Pakeisk veikiančio video-encode NI į 15."
}
t1_check() {
	lc_used renice || return
	[ "$(_ni video-encode | head -n 1)" = 15 ]
}
t1_hint="UmVpa2lhIHJlbmljZSBzdSAtbiBpciBwcm9jZXNvIFBJRCAoUElEIHJhc2kgc3UgcGdyZXApLg=="
t1_solution="cmVuaWNlIC1uIDE1IC1wICQocGdyZXAgLXggdmlkZW8tZW5jb2RlKQ=="
t1_done="video-encode veikia toliau, tik dabar užleidžia procesorių kitiems."

t2_text() {
	_daemon video-encode 15
	lc_say "Po valandos vadovas prašo grąžinti video-encode NI į 5."
	lc_goal "Pabandyk pakeisti video-encode NI į 5 ir pažiūrėk, ką atsako sistema."
}
t2_check() {
	lc_used renice || return
	lc_line_has "5" || return 1
	[ "$LC_STATUS" -ne 0 ]
}
t2_hint="UmVpa2lhIHJlbmljZSBzdSAtbiA1IGlyIHZpZGVvLWVuY29kZSBQSUQu"
t2_solution="cmVuaWNlIC1uIDUgLXAgJChwZ3JlcCAteCB2aWRlby1lbmNvZGUp"
t2_done="Permission denied: paprastas vartotojas NI gali tik didinti. Grąžinti gali administratorius su sudo."

t3_text() {
	pgrep -u "$USER" -x video-encode > /dev/null && pkill -u "$USER" -x video-encode
	[ "$(pgrep -u "$USER" -x thumb-gen | wc -l)" -ge 2 ] || { (cd "$LC_SANDBOX" && setsid ./thumb-gen > /dev/null 2>&1 &); (cd "$LC_SANDBOX" && setsid ./thumb-gen > /dev/null 2>&1 &); }
	lc_say "Veikia du thumb-gen procesai. Abu kuria miniatiūras ir neskuba."
	lc_goal "Viena renice komanda nustatyk abiem thumb-gen procesams NI 19."
}
t3_check() {
	lc_used renice || return
	local n
	for n in $(_ni thumb-gen); do [ "$n" = 19 ] || return 1; done
	[ "$(_ni thumb-gen | wc -l)" -ge 2 ]
}
t3_hint="UG8gLXAgZ2FsaW1hIHJhxaF5dGkga2VsaXMgUElELiBKdW9zIHBhcm9kbyBwZ3JlcCAteCB0aHVtYi1nZW4u"
t3_solution="cmVuaWNlIC1uIDE5IC1wICQocGdyZXAgLXggdGh1bWItZ2VuKQ=="
t3_done="Abu procesai gavo NI 19 viena komanda."

t4_text() {
	_daemon log-index
	lc_say "Kartais procesą patogiau pakeisti iš karto programoje top, kai jį ten pamatai."
	lc_goal "Programoje top pakeisk log-index NI į 10 (klavišas r), tada išeik (q)."
}
t4_check() {
	lc_used top || return
	if [ "$(_ni log-index | head -n 1)" = 10 ]; then
		pkill -u "$USER" -x log-index; pkill -u "$USER" -x thumb-gen
		return 0
	fi
	return 1
}
t4_hint="dG9wIHZpZHVqZSBwYXNwYXVzayByLCDEr3Zlc2sgbG9nLWluZGV4IFBJRCBpciByZWlrxaFtxJkgMTAu"
t4_solution="dG9wICAodGFkYSByLCBQSUQsIEVudGVyLCAxMCwgRW50ZXIsIHEp"
t4_done="NI pakeistas programoje top. Užduoties procesai sustabdyti."

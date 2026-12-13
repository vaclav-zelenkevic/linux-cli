# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "nice" (LPIC-1 103.6): nice (current value), nice -n N cmd, nice cmd & (default +10), nice -n -5 without sudo. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work. Students have no sudo: only raising niceness.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# The processes are small scripts in the sandbox, started detached (setsid) when a step is shown.
# They stop by themselves after a time limit, so nothing keeps running if the student leaves.
MISSION_TITLE="Žemesnis prioritetas: nice"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=20

# Sandbox: $1 -- sandbox folder (~/practice/nice), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Report builder that works slowly (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/report-build"
	chmod +x "$d/report-build"
	mkdir -p "$d/logs"
	seq 1 200000 > "$d/logs/app.log"
}

# _daemon NAME [NICE]: start the sandbox script NAME detached (with niceness NICE), unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid nice -n "${2:-0}" "./$1" > /dev/null 2>&1 &); }
# _ni NAME: niceness of every student's process NAME, one per line (empty if none runs).
_ni() { local p; for p in $(pgrep -u "$USER" -x "$1"); do ps -o ni= -p "$p" | tr -d ' '; done; }

mission_learned() {
	printf '%s\t%s\n' \
		"nice" "dabartinis NI (dažniausiai 0)" \
		"nice -n 19 tar -czf logs.tar.gz logs/" "ilgas darbas žemiausiu prioritetu" \
		"nice ./report-build &" "be -n prideda 10; fone" \
		"sudo nice -n -5 KOMANDA" "aukštesnis prioritetas -- tik su sudo"
}

t1_text() {
	lc_say "Kolega klausia, kokiu NI paleidžiamos tavo komandos, kai nieko nenurodai."
	lc_goal "Parodyk dabartinę NI reikšmę ir įvesk ją: answer SKAIČIUS."
}
t1_check() {
	lc_check_answer "$(nice)"
}
t1_hint="UmVpa2lhIGtvbWFuZG9zIG5pY2UgYmUgam9racWzIGFyZ3VtZW50xbMu"
t1_solution="bmljZSAgKHRhZGE6IGFuc3dlciAwKQ=="
t1_done="Numatytoji NI reikšmė -- 0."

t2_text() {
	lc_say "Darbo metu reikia supakuoti aplanką logs į archyvą logs.tar.gz. Archyvavimas neturi trukdyti kitiems."
	lc_goal "Sukurk archyvą logs.tar.gz iš aplanko logs žemiausiu prioritetu (NI 19)."
}
t2_check() {
	lc_used nice || return
	lc_line_has "19" || return 1
	tar -tzf "$LC_SANDBOX/logs.tar.gz" > /dev/null 2>&1
}
t2_hint="UmVpa2lhIG5pY2Ugc3UgLW4gMTksIG8gcG8gdG8gxK9wcmFzdG9zIHRhciBrb21hbmRvcyBhcmNoeXZ1aSBzdWt1cnRpLg=="
t2_solution="bmljZSAtbiAxOSB0YXIgLWN6ZiBsb2dzLnRhci5neiBsb2dzLw=="
t2_done="Archyvas sukurtas žemiausiu prioritetu."

t3_text() {
	lc_say "Scenarijus ./report-build kuria ataskaitą ilgai. Jį reikia paleisti fone žemesniu prioritetu, o terminalas turi likti laisvas."
	lc_goal "Paleisk ./report-build fone su numatytuoju nice padidinimu (NI 10)."
}
t3_check() {
	lc_used nice || return
	sleep 0.3
	_ni report-build | grep -qx 10
}
t3_hint="UmVpa2lhIG5pY2UgYmUgLW4gKHByaWRlZGEgMTApIGlyICYgZWlsdXTEl3MgZ2FsZS4="
t3_solution="bmljZSAuL3JlcG9ydC1idWlsZCAm"
t3_done="Be -n nice prideda 10. Procesas veikia fone su NI 10."

t4_text() {
	lc_say "Kolega prašo paleisti nice -n -5 nice, kad pamatytų, ar paprastas vartotojas gali gauti aukštesnį prioritetą."
	lc_goal "Paleisk komandą nice su NI -5 ir įvesk, kokią NI reikšmę ji iš tikrųjų gavo: answer SKAIČIUS."
}
t4_check() {
	lc_check_answer "$(nice)"
}
t4_hint="xK52ZXNrIG5pY2UgLW4gLTUgbmljZS4gUGFza3V0aW7ElyBlaWx1dMSXIC0tIGdhdXRhIE5JIHJlaWvFoW3Ely4="
t4_solution="bmljZSAtbiAtNSBuaWNlICAodGFkYTogYW5zd2VyIDAp"
t4_done="Be sudo NI sumažinti negalima: Permission denied, komanda veikia su NI 0."

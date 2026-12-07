# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "ps" (LPIC-1 103.5): ps aux | grep, --sort=-%cpu, ps -u, ps -ef (PPID). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# The processes to find are small scripts in the sandbox, started detached (setsid) when a step is shown.
# They stop by themselves after a time limit, so nothing keeps running if the student leaves.
MISSION_TITLE="Procesų paieška: ps"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=10

# Sandbox: $1 -- sandbox folder (~/practice/ps), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Report generator: waits for work (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/report-gen"
	printf '#!/bin/bash\n# Log indexer stuck in a loop: uses a whole CPU core (stops after 20 minutes).\nend=$((SECONDS + 1200))\nwhile ((SECONDS < end)); do :; done\n' > "$d/log-index"
	chmod +x "$d/report-gen" "$d/log-index"
}

# _daemon NAME: start the sandbox script NAME detached, unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid "./$1" > /dev/null 2>&1 &); }
# _pid NAME: PID of the student's process NAME.
_pid() { pgrep -u "$USER" -x "$1" | head -n 1; }

mission_learned() {
	printf '%s\t%s\n' \
		"ps aux | grep report-gen" "rasti procesą ir jo PID" \
		"ps aux --sort=-%cpu | head -5" "daugiausia CPU naudojantys" \
		"ps -u $USER" "vieno vartotojo procesai" \
		"ps -ef | grep report-gen" "PPID: kas paleido"
}

t1_text() {
	_daemon report-gen
	lc_say "Kolega sako, kad serveryje veikia ataskaitų programa report-gen. Jai stebėti reikia proceso numerio (PID)."
	lc_goal "Surask programos report-gen PID ir įvesk: answer PID."
}
t1_check() {
	local a p
	a=$(lc_answer) || return 2
	p=$(_pid report-gen)
	# The student may have stopped the program: start it again, so the step can still be done.
	[ -n "$p" ] || { _daemon report-gen; return 1; }
	[ "$a" = "$p" ]
}
t1_hint="UmVpa2lhIGtvbWFuZG9zIHBzIGF1eCBpciBmaWx0cm8gZ3JlcC4="
t1_solution="cHMgYXV4IHwgZ3JlcCByZXBvcnQtZ2VuICAodGFkYTogYW5zd2VyIFBJRCk="
t1_done="PID rastas: pagal jį procesą galima stebėti ir nutraukti."

t2_text() {
	_daemon log-index
	lc_say "Vartotojai skundžiasi, kad serveris lėtas. Reikia rasti procesą, kuris naudoja daugiausia procesoriaus."
	lc_goal "Parodyk procesus, surikiuotus pagal CPU (daugiausia -- viršuje), ir įvesk: answer PROCESO_VARDAS."
}
t2_check() {
	local a
	a=$(lc_answer) || return 2
	[ "$a" = log-index ] || [ "$a" = ./log-index ] || return 1
	pkill -u "$USER" -x log-index
	return 0
}
t2_hint="UmVpa2lhIHBzIGF1eCBzdSBwYXJpbmt0aW1pIC0tc29ydD0tJWNwdS4="
t2_solution="cHMgYXV4IC0tc29ydD0tJWNwdSB8IGhlYWQgLTUgICh0YWRhOiBhbnN3ZXIgbG9nLWluZGV4KQ=="
t2_done="Kaltininkas rastas. Šį kartą jį sustabdė kolega."

t3_text() {
	lc_say "Vadovas klausia, kokias programas serveryje paleidęs tavo vartotojas. Kitų vartotojų ir sistemos procesų jam nereikia."
	lc_goal "Parodyk tik savo vartotojo ($USER) procesus."
}
t3_check() {
	lc_used ps || return
	[ "$LC_STATUS" -eq 0 ] && lc_line_has "-u"
}
t3_hint="UmVpa2lhIHBzIHN1IHBhcmlua3RpbWkgLXUu"
t3_solution="cHMgLXUgJFVTRVI="
t3_done="Matai tik savo procesus."

t4_text() {
	_daemon report-gen
	lc_say "Programa report-gen veikia, nors niekas neprisimena, kad ją paleido. Reikia sužinoti, kuris procesas ją paleido."
	lc_goal "Surask report-gen tėvinio proceso numerį (PPID) ir įvesk: answer PPID."
}
t4_check() {
	local a p
	a=$(lc_answer) || return 2
	p=$(ps -o ppid= -p "$(_pid report-gen)" 2> /dev/null | tr -d ' ')
	[ -n "$p" ] || { _daemon report-gen; return 1; }
	[ "$a" = "$p" ]
}
t4_hint="UmVpa2lhIHBzIC1lZjogc3R1bHBlbGlzIFBQSUQu"
t4_solution="cHMgLWVmIHwgZ3JlcCByZXBvcnQtZ2VuICAodGFkYTogYW5zd2VyIFBQSUQp"
t4_done="Tėvinis procesas rastas. PPID 1 reiškia systemd: jis perima procesus, kurių tėvinis baigėsi."

# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "kill" (LPIC-1 103.5): kill PID (TERM), kill -9 PID when TERM is ignored, kill -l. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# The processes to stop are small scripts in the sandbox, started detached (setsid) when a step is shown.
# They stop by themselves after a time limit, so nothing keeps running if the student leaves.
MISSION_TITLE="Procesų nutraukimas: kill"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=30

# Sandbox: $1 -- sandbox folder (~/practice/kill), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Backup job that hangs (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 2; done\n' > "$d/backup-run"
	printf '#!/bin/bash\n# Sync job that ignores SIGTERM (stops after 1 hour).\ntrap "" TERM\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 2; done\n' > "$d/file-sync"
	chmod +x "$d/backup-run" "$d/file-sync"
}

# _daemon NAME: start the sandbox script NAME detached, unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid "./$1" > /dev/null 2>&1 &); }
# _alive NAME: the student's process NAME still runs (a signal may need a moment to arrive).
_alive() { sleep 0.3; pgrep -u "$USER" -x "$1" > /dev/null; }

mission_learned() {
	printf '%s\t%s\n' \
		"kill 2412" "prašo baigti darbą (SIGTERM, 15)" \
		"kill -9 2412" "nutraukia iš karto (SIGKILL), kai TERM nepadeda" \
		"kill -l" "visų signalų sąrašas"
}

t1_text() {
	_daemon backup-run
	lc_say "Atsarginių kopijų programa backup-run pakibo ir nieko nedaro. Ją reikia sustabdyti, bet leisti jai tvarkingai baigti darbą."
	lc_goal "Surask backup-run PID ir sustabdyk ją numatytuoju signalu."
}
t1_check() {
	lc_used kill || return
	if lc_line_has "-9" || lc_line_has "KILL"; then
		_daemon backup-run
		return 1
	fi
	! _alive backup-run
}
t1_hint="UmVpa2lhIGtvbWFuZG9zIGtpbGwgaXIgUElELCBiZSBwYXJpbmvEjWnFsy4="
t1_solution="a2lsbCBQSUQgIChQSUQgcmFzaTogcGdyZXAgYmFja3VwLXJ1bik="
t1_done="Programa gavo SIGTERM ir tvarkingai baigė darbą."

t2_text() {
	_daemon file-sync
	lc_say "Failų sinchronizavimo programa file-sync pakibo. Kolega jau bandė ją sustabdyti įprastu kill, bet ji vis tiek veikia."
	lc_goal "Surask file-sync PID ir nutrauk ją iš karto."
}
t2_check() {
	lc_used kill || return
	_alive file-sync && return 1
	return 0
}
t2_hint="UmVpa2lhIGtpbGwgc3Ugc2lnbmFsdSA5Lg=="
t2_solution="a2lsbCAtOSBQSUQgIChQSUQgcmFzaTogcGdyZXAgZmlsZS1zeW5jKQ=="
t2_done="SIGKILL negalima ignoruoti: branduolys nutraukė procesą iš karto."

t3_text() {
	lc_say "Instrukcijoje parašyta: „Po nustatymų pakeitimo nusiųsk procesui signalą HUP.“ Kolega klausia, koks šio signalo numeris."
	lc_goal "Parodyk visų signalų sąrašą ir įvesk HUP numerį: answer SKAIČIUS."
}
t3_check() { lc_check_answer 1; }
t3_hint="UmVpa2lhIGtpbGwgc3UgcGFyaW5rdGltaSAtbC4="
t3_solution="a2lsbCAtbCAgKHRhZGE6IGFuc3dlciAxKQ=="
t3_done="HUP -- 1, TERM -- 15, KILL -- 9: šiuos tris verta atsiminti."
